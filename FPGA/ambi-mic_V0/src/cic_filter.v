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
    // Simplified Capture for 4 discrete wires
    always @(posedge clk) begin
        captured_bit <= pdm_data;
    end

    // --- Integrator Stage ---
    reg [24:0] int1, int2, int3;
    wire [24:0] data_in = captured_bit ? 25'd1 : -25'sd1;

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

    // --- Down sampling and Comb Filtering ---
    reg [5:0] count;
    reg [24:0] d1_old, d2_old, d3_old;
    reg [24:0] c1, c2, c3;

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            count <= 0;
            pcm_valid <= 0;
            // Clear the valid/control signals asynchronously
            pcm_out <= 0;
        end else begin
            pcm_valid <= 0; // Default state
            
            if (count == DECIMATION_RATIO - 1) begin
                count <= 0;
                
                // --- Synchronous Comb Arithmetic ---
                // Differentiation (Comb)
                c1 <= int3 - d1_old;
                d1_old <= int3;
                
                c2 <= c1 - d2_old;
                d2_old <= c1;
                
                c3 <= c2 - d3_old;
                d3_old <= c2;
                
                // --- Final Output Selection ---
                // Shifting for <100dB SPL target. 
                // Using [18:3] gives you more "zoom" on quiet sounds.
                pcm_out <= c3[18:3];  
                pcm_valid <= 1;
                
            end else begin
                count <= count + 1;
            end
        end
    end
endmodule