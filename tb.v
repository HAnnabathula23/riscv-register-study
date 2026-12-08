`timescale 1ns/1ps
// Testbench: a fake computer around the CPU. Gives it a clock and memory,
// and counts cycles until the program says it's done.
module tb;
  parameter REGS32 = 1;              // 1 = 32 registers, 0 = 16 registers

  reg clk = 0, resetn = 0;
  always #5 clk = ~clk;              // the clock ticks forever

  wire trap, mem_valid, mem_instr;
  reg  mem_ready = 0;
  wire [31:0] mem_addr, mem_wdata;
  wire [3:0]  mem_wstrb;
  reg  [31:0] mem_rdata = 0;

  picorv32 #(.ENABLE_REGS_16_31(REGS32)) cpu (
    .clk(clk), .resetn(resetn), .trap(trap),
    .mem_valid(mem_valid), .mem_instr(mem_instr), .mem_ready(mem_ready),
    .mem_addr(mem_addr), .mem_wdata(mem_wdata),
    .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata));

  reg [7:0] mem [0:65535];           // 64 KB of memory
  reg [1023:0] hexfile;
  integer i;
  integer cycles = 0;
  integer loads = 0, stores = 0;     // trips to memory for data

  initial begin
    for (i = 0; i < 65536; i = i + 1) mem[i] = 0;
    if (!$value$plusargs("hex=%s", hexfile)) begin
      $display("No program given. Use +hex=file.hex");
      $finish(0);
    end
    $readmemh(hexfile, mem);         // load the compiled program
    repeat (10) @(posedge clk);
    resetn <= 1;                     // turn the CPU on
  end

  wire [15:0] a = {mem_addr[15:2], 2'b00};

  always @(posedge clk) begin
    mem_ready <= 0;
    if (resetn) begin
      cycles <= cycles + 1;
      if (trap) begin
        $display("FAIL: CPU crashed after %0d cycles", cycles);
        $finish(0);
      end
      if (cycles > 1000000) begin
        $display("FAIL: never finished");
        $finish(0);
      end
      if (mem_valid && !mem_ready) begin
        mem_ready <= 1;
        mem_rdata <= {mem[a+3], mem[a+2], mem[a+1], mem[a]};
        if (mem_addr == 32'h10000000 && mem_wstrb != 0) begin
          $display("cycles=%0d loads=%0d stores=%0d answer=%h",
                   cycles, loads, stores, mem_wdata);
          $finish(0);
        end else if (mem_addr < 32'h00010000) begin
          if (!mem_instr && mem_wstrb == 0) loads  <= loads + 1;
          if (!mem_instr && mem_wstrb != 0) stores <= stores + 1;
          if (mem_wstrb[0]) mem[a]   <= mem_wdata[7:0];
          if (mem_wstrb[1]) mem[a+1] <= mem_wdata[15:8];
          if (mem_wstrb[2]) mem[a+2] <= mem_wdata[23:16];
          if (mem_wstrb[3]) mem[a+3] <= mem_wdata[31:24];
        end
      end
    end
  end
endmodule
