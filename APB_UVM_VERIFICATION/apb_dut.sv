// Code your design here
module apb_slave (
      input  wire       pclk,
      input  wire       presetn,
      input  wire [1:0] paddr,
      input  wire [1:0] pwdata,
      input  wire       pselx,
      input  wire       penable,
      input  wire       pwrite,
      output reg  [1:0] prdata,
      output reg        pready,
      output wire       pslave_error
    );

      // Simple 4-location memory
      reg [1:0] mem [0:3];

      assign pslave_error = 1'b0; // No error

      always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
          pready <= 1'b0;
          prdata <= 2'b00;
          mem[0] <= 2'b00;
          mem[1] <= 2'b00;
          mem[2] <= 2'b00;
          mem[3] <= 2'b00;
        end else begin
          // Ready during the Access phase (PSEL=1 and PENABLE=1)
          if (pselx && penable) begin
            pready <= 1'b1;
            if (pwrite) begin
              // Write transfer
              mem[paddr] <= pwdata;
            end else begin
              // Read transfer
              prdata <= mem[paddr];
            end
          end else begin
            pready <= 1'b0;
          end
        end
      end

    endmodule
