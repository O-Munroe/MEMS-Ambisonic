module top (
    input  clk,              // 27MHz physique
    input  pdm_data_12,      // Entrée Physique Pin 80 (Mic 1 et 2)
    input  pdm_data_34,      // Entrée Physique Pin 81 (Mic 3 et 4)
    output reg pdm_clk,      // Horloge vers les 4 micros (~3.072 MHz)
    output [5:0] led         // Visualisation (Niveaux audio)
);

    // --- 1. Horloge Maître (PLL) ---
    wire clk_54;
    Gowin_rPLL ma_pll (
        .clkin(clk),
        .clkout(clk_54)      // Sortie 54 MHz
    );

    // --- 2. Générateur d'horloge PDM (Division par 18) ---
    reg [4:0] div_count = 0;
    always @(posedge clk_54) begin
        if (div_count == 8) begin
            pdm_clk <= ~pdm_clk;
            div_count <= 0;
        end else div_count <= div_count + 1;
    end

    // --- 3. Instanciation des 4 Filtres CIC ---
    // On crée 4 sorties audio de 16 bits chacune
    wire [15:0] pcm_1, pcm_2, pcm_3, pcm_4;
    wire ready; // Signal de synchronisation (commun aux 4)

// --- 4 Channel Ambisonic Array ---
    
    // Pair 1 (Pin 80)
    cic_filter #(.EDGE(0)) mic_L1 (.clk(pdm_clk), .pdm_data(pdm_data_12), .pcm_out(pcm_1), .pcm_valid(ready));
    cic_filter #(.EDGE(1)) mic_R2 (.clk(pdm_clk), .pdm_data(pdm_data_12), .pcm_out(pcm_2));

    // Pair 2 (Pin 81)
    cic_filter #(.EDGE(0)) mic_L3 (.clk(pdm_clk), .pdm_data(pdm_data_34), .pcm_out(pcm_3));
    cic_filter #(.EDGE(1)) mic_R4 (.clk(pdm_clk), .pdm_data(pdm_data_34), .pcm_out(pcm_4));

    // --- 4. Visualisation sur les LEDs ---
    // On affiche le niveau du Mic 1 sur les 6 LEDs pour tester
    assign led[0] = (pcm_1 > 16'h1000) ? 0 : 1;
    assign led[1] = (pcm_1 > 16'h2000) ? 0 : 1;
    assign led[2] = (pcm_1 > 16'h4000) ? 0 : 1;
    assign led[3] = (pcm_1 > 16'h6000) ? 0 : 1;
    assign led[4] = (pcm_1 > 16'h8000) ? 0 : 1;
    assign led[5] = (pcm_1 > 16'hA000) ? 0 : 1;

endmodule