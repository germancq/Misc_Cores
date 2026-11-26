/**
 * File              : memory_module.sv
 * Author            : German C.Quiveu <germancq@dte.us.es>
 * Date              : 03.04.2026
 * Last Modified Date: 03.04.2026
 * Last Modified By  : German C.Quiveu <germancq@dte.us.es>
 */

module memory_module #(
    parameter ADDR = 4,
    parameter DATA_WIDTH = 8
) (
    input clk,
    input we,
    input [ADDR-1:0] addr,
    input [DATA_WIDTH-1:0] din,
    output logic [DATA_WIDTH-1:0] dout
);

  logic [DATA_WIDTH-1:0] memory_[(2**ADDR)-1:0];


  always_ff @(posedge clk) begin
    if (we) begin
      memory_[addr] <= din;
    end else begin
      dout <= memory_[addr];
    end

  end

endmodule : memory_module


module memory_module_init #(
    parameter ADDR = 5,
    parameter DATA_WIDTH = 64,
    parameter FILE_MEM = "memory.mem"
) (
    input clk,
    input we,
    input [ADDR-1:0] addr,
    input [DATA_WIDTH-1:0] din,
    output logic [DATA_WIDTH-1:0] dout,
    input reset_values
);

  logic [DATA_WIDTH-1:0] memory_[2**ADDR-1:0];


  initial begin
    $readmemh(FILE_MEM, memory_);
  end

  always_ff @(posedge clk) begin
    if (reset_values == 1) begin
      $readmemh(FILE_MEM, memory_);
    end
    if (we == 1) begin
      memory_[addr] <= din;
    end else begin
      dout <= memory_[addr];
    end

  end


endmodule : memory_module_init

module mod_memory_module #(
    parameter ADDR = 5,
    parameter DATA_WIDTH = 64,
    parameter FILE_MEM = "memory.mem"
) (
    input clk,
    input we,
    input [(DATA_WIDTH>>3)-1:0] sel,  //byte level
    input [ADDR-1:0] addr,
    input [DATA_WIDTH-1:0] din,
    output logic [DATA_WIDTH-1:0] dout,
    input reset_values
);

  logic [DATA_WIDTH-1:0] memory_[2**ADDR-1:0];


  initial begin
    $readmemh(FILE_MEM, memory_);
  end

  logic [31:0] i;
  always_ff @(posedge clk) begin
    if (reset_values == 1) begin
      $readmemh(FILE_MEM, memory_);
    end
    if (we == 1) begin
      for (i = 0; i < (DATA_WIDTH >> 3); i++) begin
        if (sel[i] == 1) begin
          memory_[addr][i+:8] <= din[i+:8];  //[i+:8] == [(i+7):0]
        end
      end
    end else begin
      dout <= memory_[addr];
    end

  end


endmodule : mod_memory_module
