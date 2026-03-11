module top (
    input  clk,              // 27MHz from onboard osc
    input  [3:0] pdm_data,   // Pins 31, 32, 48, 49 (from the 4 arms)
    output reg pdm_clk = 0,  // Pin 70 (Yellow wire)
    output [5:0] led         
);

    // --- 1. Master Clock (54 MHz) ---
    wire clk_54;
    Gowin_rPLL ma_pll (.clkin(clk), .clkout(clk_54));

    // --- 2. PDM Clock Generator (3 MHz) ---
    reg [4:0] div_count = 0;
    always @(posedge clk_54) begin
        if (div_count == 8) begin
            pdm_clk <= ~pdm_clk;
            div_count <= 0;
        end else div_count <= div_count + 1;
    end


// --- 3. Discrete CIC Filters ---
    wire [15:0] pcm [3:0];
    wire [3:0] valids; // Array to catch all valid signals

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : mic_channels
            cic_filter mic_inst (
                .clk(pdm_clk), 
                .resetn(pll_lock)
                .pdm_data(pdm_data[i]), 
                .pcm_out(pcm[i]),
                .pcm_valid(valids[i]) // Each gets its own bit
            );
        end
    endgenerate

    // Use only the first valid signal as the master sync
    wire pcm_ready = valids[0];

    // --- 4. Level Visualization (Mic 1) ---
    wire [15:0] abs_pcm0 = pcm[0][15] ? (~pcm[0] + 1) : pcm[0];
    assign led = ~( {6{abs_pcm0 > 16'h0200}} & 6'b000001 |
                    {6{abs_pcm0 > 16'h0800}} & 6'b000011 |
                    {6{abs_pcm0 > 16'h2000}} & 6'b000111 |
                    {6{abs_pcm0 > 16'h4000}} & 6'b001111 |
                    {6{abs_pcm0 > 16'h6000}} & 6'b011111 |
                    {6{abs_pcm0 > 16'h7F00}} & 6'b111111 );

endmodule