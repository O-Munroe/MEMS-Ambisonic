module cic_filter #(
    parameter EDGE = 0 // 0 for Rising Edge (Left), 1 for Falling Edge (Right)
)(
    input clk,
    input resetn,
    input pdm_data,
    output reg [15:0] pcm_out,
    output reg pcm_valid
);

    parameter DECIMATION_RATIO = 60; // 3MHz / 60 = 50kHz

    // --- Data Capture Logic ---
    // We capture the data on a internal register to ensure timing stability
    reg captured_bit;
    always @(posedge clk or negedge clk) begin
        if (EDGE == 0) begin
            if (clk) captured_bit <= pdm_data; // Capture on High
        end else begin
            if (!clk) captured_bit <= pdm_data; // Capture on Low
        end
    end

    // --- Integrator Stage ---
    reg [24:0] int1, int2, int3;
    wire [24:0] data_in = captured_bit ? 25'd1 : 25'sd0;

    // Use the PDM clock to drive the integration
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            int1 <= 0; int2 <= 0; int3 <= 0;
        end else begin
            int1 <= int1 + data_in;
            int2 <= int2 + int1;
            int3 <= int3 + int2;
        end
    end

    // --- Décimation & Étage Peigne (Comb) ---
    reg [5:0] count;
    reg [24:0] d1, d1_old, d2, d2_old, d3, d3_old;
    reg [24:0] c1, c2, c3;

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            count <= 0;
            pcm_valid <= 0;
        end else begin
            pcm_valid <= 0;
            if (count == DECIMATION_RATIO - 1) begin
                count <= 0;
                
                // Différenciation (Comb)
                c1 <= int3 - d1_old;
                d1_old <= int3;
                
                c2 <= c1 - d2_old;
                d2_old <= c1;
                
                c3 <= c2 - d3_old;
                d3_old <= c2;
                
                // Sortie finale (tronquée à 16 bits)
                pcm_out <= c3[24:9]; 
                pcm_valid <= 1;
            end else begin
                count <= count + 1;
            end
        end
    end
endmodule