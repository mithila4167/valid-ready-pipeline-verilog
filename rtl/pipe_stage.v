`timescale 1ns/1ps

module pipe_stage #(
    parameter WIDTH = 32
)(
    input  wire                 clk,
    input  wire                 rst_n,

    // control
    input  wire                 flush,      // drop current data
    input  wire                 enable,     // clock enable (low power optional)

    // upstream interface
    input  wire                 in_valid,
    output wire                 in_ready,
    input  wire [WIDTH-1:0]     in_data,

    // downstream interface
    output wire                 out_valid,
    input  wire                 out_ready,
    output wire [WIDTH-1:0]     out_data
);

    //---------------------------------------------------------
    // Internal storage
    //---------------------------------------------------------
    reg                 valid_q;
    reg [WIDTH-1:0]     data_q;

    //---------------------------------------------------------
    // Ready Generation (Backpressure logic)
    //---------------------------------------------------------
    // We can accept new data if:
    // 1) current stage empty
    // 2) downstream is ready and we will forward current data
    assign in_ready = (!valid_q) || (out_ready);

    //---------------------------------------------------------
    // Next state logic
    //---------------------------------------------------------
    wire accept_input  = in_valid  && in_ready;
    wire send_output   = valid_q   && out_ready;

    //---------------------------------------------------------
    // Sequential Logic
    //---------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_q <= 1'b0;
            data_q  <= {WIDTH{1'b0}};
        end
        else if (enable) begin

            // flush has highest priority
            if (flush) begin
                valid_q <= 1'b0;
            end
            else begin
                case ({accept_input, send_output})

                    // hold state (stall)
                    2'b00: begin
                        valid_q <= valid_q;
                        data_q  <= data_q;
                    end

                    // consume only (downstream took data)
                    2'b01: begin
                        valid_q <= 1'b0;
                    end

                    // load only (stage empty)
                    2'b10: begin
                        valid_q <= 1'b1;
                        data_q  <= in_data;
                    end

                    // simultaneous forward (bubble free pipeline)
                    2'b11: begin
                        valid_q <= 1'b1;
                        data_q  <= in_data;
                    end
                endcase
            end
        end
    end

    //---------------------------------------------------------
    // Outputs
    //---------------------------------------------------------
    assign out_valid = valid_q;
    assign out_data  = data_q;

endmodule  