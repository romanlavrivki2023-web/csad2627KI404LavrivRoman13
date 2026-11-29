module uart_rx_8_16
  (input  clk,
   input  rst,
   input  os_tick,
   input  rx,
   output [7:0] rx_data,
   output rx_valid,
   output rx_frame_err);
  reg [1:0] state;
  reg rx_meta;
  reg rx_sync;
  reg rx_prev;
  reg [3:0] tick_cnt;
  reg [2:0] bit_idx;
  reg [7:0] shreg;
  wire n186_o;
  wire n188_o;
  wire n190_o;
  wire n197_o;
  wire n198_o;
  wire [1:0] n200_o;
  wire [3:0] n202_o;
  wire n204_o;
  wire [31:0] n205_o;
  wire n207_o;
  wire n208_o;
  wire [1:0] n211_o;
  wire [2:0] n213_o;
  wire [31:0] n214_o;
  wire [31:0] n216_o;
  wire [3:0] n217_o;
  wire [1:0] n218_o;
  wire [3:0] n220_o;
  wire n221_o;
  wire n222_o;
  wire [3:0] n223_o;
  wire n224_o;
  wire n226_o;
  wire [31:0] n227_o;
  wire n229_o;
  wire [6:0] n230_o;
  wire [7:0] n231_o;
  wire [31:0] n232_o;
  wire n234_o;
  wire [31:0] n235_o;
  wire [31:0] n237_o;
  wire [2:0] n238_o;
  wire [1:0] n240_o;
  wire [2:0] n241_o;
  wire [31:0] n242_o;
  wire [31:0] n244_o;
  wire [3:0] n245_o;
  wire n246_o;
  wire [3:0] n248_o;
  wire [2:0] n249_o;
  wire [7:0] n250_o;
  wire n251_o;
  wire [3:0] n252_o;
  wire n253_o;
  wire n254_o;
  wire n256_o;
  wire [31:0] n257_o;
  wire n259_o;
  wire n262_o;
  wire n265_o;
  wire [31:0] n266_o;
  wire [31:0] n268_o;
  wire [3:0] n269_o;
  wire [7:0] n270_o;
  wire n272_o;
  wire n274_o;
  wire [1:0] n276_o;
  wire [3:0] n278_o;
  wire n279_o;
  wire n281_o;
  wire n283_o;
  wire n284_o;
  wire [3:0] n285_o;
  wire n287_o;
  wire [3:0] n288_o;
  reg [7:0] n290_o;
  reg n293_o;
  reg n296_o;
  reg [1:0] n298_o;
  reg [3:0] n300_o;
  reg [2:0] n302_o;
  reg [7:0] n304_o;
  wire [7:0] n306_o;
  wire n308_o;
  wire n311_o;
  wire [1:0] n314_o;
  wire [3:0] n316_o;
  wire [2:0] n318_o;
  wire [7:0] n320_o;
  reg [1:0] n329_q;
  reg n330_q;
  reg n331_q;
  reg n332_q;
  reg [3:0] n333_q;
  reg [2:0] n334_q;
  reg [7:0] n335_q;
  reg [7:0] n336_q;
  reg n337_q;
  reg n338_q;
  assign rx_data = n336_q;
  assign rx_valid = n337_q;
  assign rx_frame_err = n338_q;
  /* ../src/uart_rx.vhd:38:12  */
  always @*
    state = n329_q; // (isignal)
  initial
    state = 2'b00;
  /* ../src/uart_rx.vhd:41:12  */
  always @*
    rx_meta = n330_q; // (isignal)
  initial
    rx_meta = 1'b1;
  /* ../src/uart_rx.vhd:41:21  */
  always @*
    rx_sync = n331_q; // (isignal)
  initial
    rx_sync = 1'b1;
  /* ../src/uart_rx.vhd:41:30  */
  always @*
    rx_prev = n332_q; // (isignal)
  initial
    rx_prev = 1'b1;
  /* ../src/uart_rx.vhd:43:12  */
  always @*
    tick_cnt = n333_q; // (isignal)
  initial
    tick_cnt = 4'b0000;
  /* ../src/uart_rx.vhd:44:12  */
  always @*
    bit_idx = n334_q; // (isignal)
  initial
    bit_idx = 3'b000;
  /* ../src/uart_rx.vhd:45:12  */
  always @*
    shreg = n335_q; // (isignal)
  initial
    shreg = 8'b00000000;
  /* ../src/uart_rx.vhd:52:13  */
  assign n186_o = rst ? 1'b1 : rx;
  /* ../src/uart_rx.vhd:52:13  */
  assign n188_o = rst ? 1'b1 : rx_meta;
  /* ../src/uart_rx.vhd:52:13  */
  assign n190_o = rst ? 1'b1 : rx_sync;
  /* ../src/uart_rx.vhd:81:54  */
  assign n197_o = ~rx_sync;
  /* ../src/uart_rx.vhd:81:42  */
  assign n198_o = n197_o & rx_prev;
  /* ../src/uart_rx.vhd:81:25  */
  assign n200_o = n198_o ? 2'b01 : state;
  /* ../src/uart_rx.vhd:81:25  */
  assign n202_o = n198_o ? 4'b0000 : tick_cnt;
  /* ../src/uart_rx.vhd:80:21  */
  assign n204_o = state == 2'b00;
  /* ../src/uart_rx.vhd:89:41  */
  assign n205_o = {28'b0, tick_cnt};  //  uext
  /* ../src/uart_rx.vhd:89:41  */
  assign n207_o = n205_o == 32'b00000000000000000000000000000111;
  /* ../src/uart_rx.vhd:91:44  */
  assign n208_o = ~rx_sync;
  /* ../src/uart_rx.vhd:91:33  */
  assign n211_o = n208_o ? 2'b10 : 2'b00;
  /* ../src/uart_rx.vhd:88:25  */
  assign n213_o = n224_o ? 3'b000 : bit_idx;
  /* ../src/uart_rx.vhd:98:54  */
  assign n214_o = {28'b0, tick_cnt};  //  uext
  /* ../src/uart_rx.vhd:98:54  */
  assign n216_o = n214_o + 32'b00000000000000000000000000000001;
  /* ../src/uart_rx.vhd:98:45  */
  assign n217_o = n216_o[3:0];  // trunc
  /* ../src/uart_rx.vhd:88:25  */
  assign n218_o = n222_o ? n211_o : state;
  /* ../src/uart_rx.vhd:89:29  */
  assign n220_o = n207_o ? 4'b0000 : n217_o;
  /* ../src/uart_rx.vhd:89:29  */
  assign n221_o = n208_o & n207_o;
  /* ../src/uart_rx.vhd:88:25  */
  assign n222_o = n207_o & os_tick;
  /* ../src/uart_rx.vhd:88:25  */
  assign n223_o = os_tick ? n220_o : tick_cnt;
  /* ../src/uart_rx.vhd:88:25  */
  assign n224_o = n221_o & os_tick;
  /* ../src/uart_rx.vhd:87:21  */
  assign n226_o = state == 2'b01;
  /* ../src/uart_rx.vhd:105:41  */
  assign n227_o = {28'b0, tick_cnt};  //  uext
  /* ../src/uart_rx.vhd:105:41  */
  assign n229_o = n227_o == 32'b00000000000000000000000000001111;
  /* ../src/uart_rx.vhd:107:60  */
  assign n230_o = shreg[7:1];
  /* ../src/uart_rx.vhd:107:53  */
  assign n231_o = {rx_sync, n230_o};
  /* ../src/uart_rx.vhd:108:44  */
  assign n232_o = {29'b0, bit_idx};  //  uext
  /* ../src/uart_rx.vhd:108:44  */
  assign n234_o = n232_o == 32'b00000000000000000000000000000111;
  /* ../src/uart_rx.vhd:111:56  */
  assign n235_o = {29'b0, bit_idx};  //  uext
  /* ../src/uart_rx.vhd:111:56  */
  assign n237_o = n235_o + 32'b00000000000000000000000000000001;
  /* ../src/uart_rx.vhd:111:48  */
  assign n238_o = n237_o[2:0];  // trunc
  /* ../src/uart_rx.vhd:104:25  */
  assign n240_o = n251_o ? 2'b11 : state;
  /* ../src/uart_rx.vhd:108:33  */
  assign n241_o = n234_o ? bit_idx : n238_o;
  /* ../src/uart_rx.vhd:114:54  */
  assign n242_o = {28'b0, tick_cnt};  //  uext
  /* ../src/uart_rx.vhd:114:54  */
  assign n244_o = n242_o + 32'b00000000000000000000000000000001;
  /* ../src/uart_rx.vhd:114:45  */
  assign n245_o = n244_o[3:0];  // trunc
  /* ../src/uart_rx.vhd:105:29  */
  assign n246_o = n234_o & n229_o;
  /* ../src/uart_rx.vhd:105:29  */
  assign n248_o = n229_o ? 4'b0000 : n245_o;
  /* ../src/uart_rx.vhd:104:25  */
  assign n249_o = n253_o ? n241_o : bit_idx;
  /* ../src/uart_rx.vhd:104:25  */
  assign n250_o = n254_o ? n231_o : shreg;
  /* ../src/uart_rx.vhd:104:25  */
  assign n251_o = n246_o & os_tick;
  /* ../src/uart_rx.vhd:104:25  */
  assign n252_o = os_tick ? n248_o : tick_cnt;
  /* ../src/uart_rx.vhd:104:25  */
  assign n253_o = n229_o & os_tick;
  /* ../src/uart_rx.vhd:104:25  */
  assign n254_o = n229_o & os_tick;
  /* ../src/uart_rx.vhd:103:21  */
  assign n256_o = state == 2'b10;
  /* ../src/uart_rx.vhd:121:41  */
  assign n257_o = {28'b0, tick_cnt};  //  uext
  /* ../src/uart_rx.vhd:121:41  */
  assign n259_o = n257_o == 32'b00000000000000000000000000001111;
  /* ../src/uart_rx.vhd:124:33  */
  assign n262_o = rx_sync ? 1'b1 : 1'b0;
  /* ../src/uart_rx.vhd:124:33  */
  assign n265_o = rx_sync ? 1'b0 : 1'b1;
  /* ../src/uart_rx.vhd:131:54  */
  assign n266_o = {28'b0, tick_cnt};  //  uext
  /* ../src/uart_rx.vhd:131:54  */
  assign n268_o = n266_o + 32'b00000000000000000000000000000001;
  /* ../src/uart_rx.vhd:131:45  */
  assign n269_o = n268_o[3:0];  // trunc
  /* ../src/uart_rx.vhd:120:25  */
  assign n270_o = n279_o ? shreg : n336_q;
  /* ../src/uart_rx.vhd:121:29  */
  assign n272_o = n259_o ? n262_o : 1'b0;
  /* ../src/uart_rx.vhd:121:29  */
  assign n274_o = n259_o ? n265_o : 1'b0;
  /* ../src/uart_rx.vhd:120:25  */
  assign n276_o = n284_o ? 2'b00 : state;
  /* ../src/uart_rx.vhd:121:29  */
  assign n278_o = n259_o ? 4'b0000 : n269_o;
  /* ../src/uart_rx.vhd:120:25  */
  assign n279_o = n259_o & os_tick;
  /* ../src/uart_rx.vhd:120:25  */
  assign n281_o = os_tick ? n272_o : 1'b0;
  /* ../src/uart_rx.vhd:120:25  */
  assign n283_o = os_tick ? n274_o : 1'b0;
  /* ../src/uart_rx.vhd:120:25  */
  assign n284_o = n259_o & os_tick;
  /* ../src/uart_rx.vhd:120:25  */
  assign n285_o = os_tick ? n278_o : tick_cnt;
  /* ../src/uart_rx.vhd:119:21  */
  assign n287_o = state == 2'b11;
  assign n288_o = {n287_o, n256_o, n226_o, n204_o};
  /* ../src/uart_rx.vhd:77:17  */
  always @*
    case (n288_o)
      4'b1000: n290_o = n270_o;
      4'b0100: n290_o = n336_q;
      4'b0010: n290_o = n336_q;
      4'b0001: n290_o = n336_q;
      default: n290_o = 8'bX;
    endcase
  /* ../src/uart_rx.vhd:77:17  */
  always @*
    case (n288_o)
      4'b1000: n293_o = n281_o;
      4'b0100: n293_o = 1'b0;
      4'b0010: n293_o = 1'b0;
      4'b0001: n293_o = 1'b0;
      default: n293_o = 1'bX;
    endcase
  /* ../src/uart_rx.vhd:77:17  */
  always @*
    case (n288_o)
      4'b1000: n296_o = n283_o;
      4'b0100: n296_o = 1'b0;
      4'b0010: n296_o = 1'b0;
      4'b0001: n296_o = 1'b0;
      default: n296_o = 1'bX;
    endcase
  /* ../src/uart_rx.vhd:77:17  */
  always @*
    case (n288_o)
      4'b1000: n298_o = n276_o;
      4'b0100: n298_o = n240_o;
      4'b0010: n298_o = n218_o;
      4'b0001: n298_o = n200_o;
      default: n298_o = 2'bX;
    endcase
  /* ../src/uart_rx.vhd:77:17  */
  always @*
    case (n288_o)
      4'b1000: n300_o = n285_o;
      4'b0100: n300_o = n252_o;
      4'b0010: n300_o = n223_o;
      4'b0001: n300_o = n202_o;
      default: n300_o = 4'bX;
    endcase
  /* ../src/uart_rx.vhd:77:17  */
  always @*
    case (n288_o)
      4'b1000: n302_o = bit_idx;
      4'b0100: n302_o = n249_o;
      4'b0010: n302_o = n213_o;
      4'b0001: n302_o = bit_idx;
      default: n302_o = 3'bX;
    endcase
  /* ../src/uart_rx.vhd:77:17  */
  always @*
    case (n288_o)
      4'b1000: n304_o = shreg;
      4'b0100: n304_o = n250_o;
      4'b0010: n304_o = shreg;
      4'b0001: n304_o = shreg;
      default: n304_o = 8'bX;
    endcase
  /* ../src/uart_rx.vhd:70:13  */
  assign n306_o = rst ? 8'b00000000 : n290_o;
  /* ../src/uart_rx.vhd:70:13  */
  assign n308_o = rst ? 1'b0 : n293_o;
  /* ../src/uart_rx.vhd:70:13  */
  assign n311_o = rst ? 1'b0 : n296_o;
  /* ../src/uart_rx.vhd:70:13  */
  assign n314_o = rst ? 2'b00 : n298_o;
  /* ../src/uart_rx.vhd:70:13  */
  assign n316_o = rst ? 4'b0000 : n300_o;
  /* ../src/uart_rx.vhd:70:13  */
  assign n318_o = rst ? 3'b000 : n302_o;
  /* ../src/uart_rx.vhd:70:13  */
  assign n320_o = rst ? 8'b00000000 : n304_o;
  /* ../src/uart_rx.vhd:66:9  */
  always @(posedge clk)
    n329_q <= n314_o;
  initial
    n329_q = 2'b00;
  /* ../src/uart_rx.vhd:51:9  */
  always @(posedge clk)
    n330_q <= n186_o;
  initial
    n330_q = 1'b1;
  /* ../src/uart_rx.vhd:51:9  */
  always @(posedge clk)
    n331_q <= n188_o;
  initial
    n331_q = 1'b1;
  /* ../src/uart_rx.vhd:51:9  */
  always @(posedge clk)
    n332_q <= n190_o;
  initial
    n332_q = 1'b1;
  /* ../src/uart_rx.vhd:66:9  */
  always @(posedge clk)
    n333_q <= n316_o;
  initial
    n333_q = 4'b0000;
  /* ../src/uart_rx.vhd:66:9  */
  always @(posedge clk)
    n334_q <= n318_o;
  initial
    n334_q = 3'b000;
  /* ../src/uart_rx.vhd:66:9  */
  always @(posedge clk)
    n335_q <= n320_o;
  initial
    n335_q = 8'b00000000;
  /* ../src/uart_rx.vhd:66:9  */
  always @(posedge clk)
    n336_q <= n306_o;
  /* ../src/uart_rx.vhd:66:9  */
  always @(posedge clk)
    n337_q <= n308_o;
  /* ../src/uart_rx.vhd:66:9  */
  always @(posedge clk)
    n338_q <= n311_o;
endmodule

module uart_tx_8_16
  (input  clk,
   input  rst,
   input  os_tick,
   input  tx_start,
   input  [7:0] tx_data,
   output tx,
   output tx_busy,
   output tx_done);
  reg [1:0] state;
  reg [3:0] tick_cnt;
  reg [2:0] bit_idx;
  reg [7:0] shreg;
  reg tx_reg;
  wire n48_o;
  wire n49_o;
  wire [1:0] n54_o;
  wire [3:0] n56_o;
  wire [7:0] n57_o;
  wire n59_o;
  wire [31:0] n60_o;
  wire n62_o;
  wire [31:0] n63_o;
  wire [31:0] n65_o;
  wire [3:0] n66_o;
  wire [1:0] n68_o;
  wire [3:0] n70_o;
  wire [2:0] n72_o;
  wire n73_o;
  wire [3:0] n74_o;
  wire n75_o;
  wire n77_o;
  wire n78_o;
  wire [31:0] n79_o;
  wire n81_o;
  wire [6:0] n82_o;
  wire [7:0] n84_o;
  wire [31:0] n85_o;
  wire n87_o;
  wire [31:0] n88_o;
  wire [31:0] n90_o;
  wire [2:0] n91_o;
  wire [1:0] n93_o;
  wire [2:0] n94_o;
  wire [31:0] n95_o;
  wire [31:0] n97_o;
  wire [3:0] n98_o;
  wire n99_o;
  wire [3:0] n101_o;
  wire [2:0] n102_o;
  wire [7:0] n103_o;
  wire n104_o;
  wire [3:0] n105_o;
  wire n106_o;
  wire n107_o;
  wire n109_o;
  wire [31:0] n110_o;
  wire n112_o;
  wire [31:0] n113_o;
  wire [31:0] n115_o;
  wire [3:0] n116_o;
  wire n119_o;
  wire [1:0] n121_o;
  wire [3:0] n123_o;
  wire n125_o;
  wire n126_o;
  wire [3:0] n127_o;
  wire n129_o;
  wire [3:0] n130_o;
  reg n133_o;
  reg [1:0] n135_o;
  reg [3:0] n137_o;
  reg [2:0] n139_o;
  reg [7:0] n141_o;
  reg n146_o;
  wire n148_o;
  wire [1:0] n151_o;
  wire [3:0] n153_o;
  wire [2:0] n155_o;
  wire [7:0] n157_o;
  wire n159_o;
  reg [1:0] n167_q;
  reg [3:0] n168_q;
  reg [2:0] n169_q;
  reg [7:0] n170_q;
  reg n171_q;
  reg n172_q;
  assign tx = tx_reg;
  assign tx_busy = n49_o;
  assign tx_done = n172_q;
  /* ../src/uart_tx.vhd:36:12  */
  always @*
    state = n167_q; // (isignal)
  initial
    state = 2'b00;
  /* ../src/uart_tx.vhd:39:12  */
  always @*
    tick_cnt = n168_q; // (isignal)
  initial
    tick_cnt = 4'b0000;
  /* ../src/uart_tx.vhd:41:12  */
  always @*
    bit_idx = n169_q; // (isignal)
  initial
    bit_idx = 3'b000;
  /* ../src/uart_tx.vhd:43:12  */
  always @*
    shreg = n170_q; // (isignal)
  initial
    shreg = 8'b00000000;
  /* ../src/uart_tx.vhd:45:12  */
  always @*
    tx_reg = n171_q; // (isignal)
  initial
    tx_reg = 1'b1;
  /* ../src/uart_tx.vhd:49:31  */
  assign n48_o = state == 2'b00;
  /* ../src/uart_tx.vhd:49:20  */
  assign n49_o = n48_o ? 1'b0 : 1'b1;
  /* ../src/uart_tx.vhd:68:25  */
  assign n54_o = tx_start ? 2'b01 : state;
  /* ../src/uart_tx.vhd:68:25  */
  assign n56_o = tx_start ? 4'b0000 : tick_cnt;
  /* ../src/uart_tx.vhd:68:25  */
  assign n57_o = tx_start ? tx_data : shreg;
  /* ../src/uart_tx.vhd:66:21  */
  assign n59_o = state == 2'b00;
  /* ../src/uart_tx.vhd:78:41  */
  assign n60_o = {28'b0, tick_cnt};  //  uext
  /* ../src/uart_tx.vhd:78:41  */
  assign n62_o = n60_o == 32'b00000000000000000000000000001111;
  /* ../src/uart_tx.vhd:83:54  */
  assign n63_o = {28'b0, tick_cnt};  //  uext
  /* ../src/uart_tx.vhd:83:54  */
  assign n65_o = n63_o + 32'b00000000000000000000000000000001;
  /* ../src/uart_tx.vhd:83:45  */
  assign n66_o = n65_o[3:0];  // trunc
  /* ../src/uart_tx.vhd:77:25  */
  assign n68_o = n73_o ? 2'b10 : state;
  /* ../src/uart_tx.vhd:78:29  */
  assign n70_o = n62_o ? 4'b0000 : n66_o;
  /* ../src/uart_tx.vhd:77:25  */
  assign n72_o = n75_o ? 3'b000 : bit_idx;
  /* ../src/uart_tx.vhd:77:25  */
  assign n73_o = n62_o & os_tick;
  /* ../src/uart_tx.vhd:77:25  */
  assign n74_o = os_tick ? n70_o : tick_cnt;
  /* ../src/uart_tx.vhd:77:25  */
  assign n75_o = n62_o & os_tick;
  /* ../src/uart_tx.vhd:75:21  */
  assign n77_o = state == 2'b01;
  /* ../src/uart_tx.vhd:89:40  */
  assign n78_o = shreg[0];
  /* ../src/uart_tx.vhd:91:41  */
  assign n79_o = {28'b0, tick_cnt};  //  uext
  /* ../src/uart_tx.vhd:91:41  */
  assign n81_o = n79_o == 32'b00000000000000000000000000001111;
  /* ../src/uart_tx.vhd:93:56  */
  assign n82_o = shreg[7:1];
  /* ../src/uart_tx.vhd:93:49  */
  assign n84_o = {1'b0, n82_o};
  /* ../src/uart_tx.vhd:94:44  */
  assign n85_o = {29'b0, bit_idx};  //  uext
  /* ../src/uart_tx.vhd:94:44  */
  assign n87_o = n85_o == 32'b00000000000000000000000000000111;
  /* ../src/uart_tx.vhd:97:56  */
  assign n88_o = {29'b0, bit_idx};  //  uext
  /* ../src/uart_tx.vhd:97:56  */
  assign n90_o = n88_o + 32'b00000000000000000000000000000001;
  /* ../src/uart_tx.vhd:97:48  */
  assign n91_o = n90_o[2:0];  // trunc
  /* ../src/uart_tx.vhd:90:25  */
  assign n93_o = n104_o ? 2'b11 : state;
  /* ../src/uart_tx.vhd:94:33  */
  assign n94_o = n87_o ? bit_idx : n91_o;
  /* ../src/uart_tx.vhd:100:54  */
  assign n95_o = {28'b0, tick_cnt};  //  uext
  /* ../src/uart_tx.vhd:100:54  */
  assign n97_o = n95_o + 32'b00000000000000000000000000000001;
  /* ../src/uart_tx.vhd:100:45  */
  assign n98_o = n97_o[3:0];  // trunc
  /* ../src/uart_tx.vhd:91:29  */
  assign n99_o = n87_o & n81_o;
  /* ../src/uart_tx.vhd:91:29  */
  assign n101_o = n81_o ? 4'b0000 : n98_o;
  /* ../src/uart_tx.vhd:90:25  */
  assign n102_o = n106_o ? n94_o : bit_idx;
  /* ../src/uart_tx.vhd:90:25  */
  assign n103_o = n107_o ? n84_o : shreg;
  /* ../src/uart_tx.vhd:90:25  */
  assign n104_o = n99_o & os_tick;
  /* ../src/uart_tx.vhd:90:25  */
  assign n105_o = os_tick ? n101_o : tick_cnt;
  /* ../src/uart_tx.vhd:90:25  */
  assign n106_o = n81_o & os_tick;
  /* ../src/uart_tx.vhd:90:25  */
  assign n107_o = n81_o & os_tick;
  /* ../src/uart_tx.vhd:88:21  */
  assign n109_o = state == 2'b10;
  /* ../src/uart_tx.vhd:108:41  */
  assign n110_o = {28'b0, tick_cnt};  //  uext
  /* ../src/uart_tx.vhd:108:41  */
  assign n112_o = n110_o == 32'b00000000000000000000000000001111;
  /* ../src/uart_tx.vhd:113:54  */
  assign n113_o = {28'b0, tick_cnt};  //  uext
  /* ../src/uart_tx.vhd:113:54  */
  assign n115_o = n113_o + 32'b00000000000000000000000000000001;
  /* ../src/uart_tx.vhd:113:45  */
  assign n116_o = n115_o[3:0];  // trunc
  /* ../src/uart_tx.vhd:108:29  */
  assign n119_o = n112_o ? 1'b1 : 1'b0;
  /* ../src/uart_tx.vhd:107:25  */
  assign n121_o = n126_o ? 2'b00 : state;
  /* ../src/uart_tx.vhd:108:29  */
  assign n123_o = n112_o ? 4'b0000 : n116_o;
  /* ../src/uart_tx.vhd:107:25  */
  assign n125_o = os_tick ? n119_o : 1'b0;
  /* ../src/uart_tx.vhd:107:25  */
  assign n126_o = n112_o & os_tick;
  /* ../src/uart_tx.vhd:107:25  */
  assign n127_o = os_tick ? n123_o : tick_cnt;
  /* ../src/uart_tx.vhd:105:21  */
  assign n129_o = state == 2'b11;
  assign n130_o = {n129_o, n109_o, n77_o, n59_o};
  /* ../src/uart_tx.vhd:63:17  */
  always @*
    case (n130_o)
      4'b1000: n133_o = n125_o;
      4'b0100: n133_o = 1'b0;
      4'b0010: n133_o = 1'b0;
      4'b0001: n133_o = 1'b0;
      default: n133_o = 1'bX;
    endcase
  /* ../src/uart_tx.vhd:63:17  */
  always @*
    case (n130_o)
      4'b1000: n135_o = n121_o;
      4'b0100: n135_o = n93_o;
      4'b0010: n135_o = n68_o;
      4'b0001: n135_o = n54_o;
      default: n135_o = 2'bX;
    endcase
  /* ../src/uart_tx.vhd:63:17  */
  always @*
    case (n130_o)
      4'b1000: n137_o = n127_o;
      4'b0100: n137_o = n105_o;
      4'b0010: n137_o = n74_o;
      4'b0001: n137_o = n56_o;
      default: n137_o = 4'bX;
    endcase
  /* ../src/uart_tx.vhd:63:17  */
  always @*
    case (n130_o)
      4'b1000: n139_o = bit_idx;
      4'b0100: n139_o = n102_o;
      4'b0010: n139_o = n72_o;
      4'b0001: n139_o = bit_idx;
      default: n139_o = 3'bX;
    endcase
  /* ../src/uart_tx.vhd:63:17  */
  always @*
    case (n130_o)
      4'b1000: n141_o = shreg;
      4'b0100: n141_o = n103_o;
      4'b0010: n141_o = shreg;
      4'b0001: n141_o = n57_o;
      default: n141_o = 8'bX;
    endcase
  /* ../src/uart_tx.vhd:63:17  */
  always @*
    case (n130_o)
      4'b1000: n146_o = 1'b1;
      4'b0100: n146_o = n78_o;
      4'b0010: n146_o = 1'b0;
      4'b0001: n146_o = 1'b1;
      default: n146_o = 1'bX;
    endcase
  /* ../src/uart_tx.vhd:56:13  */
  assign n148_o = rst ? 1'b0 : n133_o;
  /* ../src/uart_tx.vhd:56:13  */
  assign n151_o = rst ? 2'b00 : n135_o;
  /* ../src/uart_tx.vhd:56:13  */
  assign n153_o = rst ? 4'b0000 : n137_o;
  /* ../src/uart_tx.vhd:56:13  */
  assign n155_o = rst ? 3'b000 : n139_o;
  /* ../src/uart_tx.vhd:56:13  */
  assign n157_o = rst ? 8'b00000000 : n141_o;
  /* ../src/uart_tx.vhd:56:13  */
  assign n159_o = rst ? 1'b1 : n146_o;
  /* ../src/uart_tx.vhd:53:9  */
  always @(posedge clk)
    n167_q <= n151_o;
  initial
    n167_q = 2'b00;
  /* ../src/uart_tx.vhd:53:9  */
  always @(posedge clk)
    n168_q <= n153_o;
  initial
    n168_q = 4'b0000;
  /* ../src/uart_tx.vhd:53:9  */
  always @(posedge clk)
    n169_q <= n155_o;
  initial
    n169_q = 3'b000;
  /* ../src/uart_tx.vhd:53:9  */
  always @(posedge clk)
    n170_q <= n157_o;
  initial
    n170_q = 8'b00000000;
  /* ../src/uart_tx.vhd:53:9  */
  always @(posedge clk)
    n171_q <= n159_o;
  initial
    n171_q = 1'b1;
  /* ../src/uart_tx.vhd:53:9  */
  always @(posedge clk)
    n172_q <= n148_o;
endmodule

module uart_baud_gen_25000000_31250_16
  (input  clk,
   input  rst,
   output os_tick);
  reg [5:0] cnt;
  wire [31:0] n17_o;
  wire n19_o;
  wire [31:0] n20_o;
  wire [31:0] n22_o;
  wire [5:0] n23_o;
  wire n26_o;
  wire [5:0] n28_o;
  wire n30_o;
  wire [5:0] n32_o;
  reg [5:0] n36_q;
  reg n37_q;
  assign os_tick = n37_q;
  /* ../src/uart_baud_gen.vhd:36:12  */
  always @*
    cnt = n36_q; // (isignal)
  initial
    cnt = 6'b000000;
  /* ../src/uart_baud_gen.vhd:47:23  */
  assign n17_o = {26'b0, cnt};  //  uext
  /* ../src/uart_baud_gen.vhd:47:23  */
  assign n19_o = n17_o == 32'b00000000000000000000000000110001;
  /* ../src/uart_baud_gen.vhd:51:32  */
  assign n20_o = {26'b0, cnt};  //  uext
  /* ../src/uart_baud_gen.vhd:51:32  */
  assign n22_o = n20_o + 32'b00000000000000000000000000000001;
  /* ../src/uart_baud_gen.vhd:51:28  */
  assign n23_o = n22_o[5:0];  // trunc
  /* ../src/uart_baud_gen.vhd:47:13  */
  assign n26_o = n19_o ? 1'b1 : 1'b0;
  /* ../src/uart_baud_gen.vhd:47:13  */
  assign n28_o = n19_o ? 6'b000000 : n23_o;
  /* ../src/uart_baud_gen.vhd:44:13  */
  assign n30_o = rst ? 1'b0 : n26_o;
  /* ../src/uart_baud_gen.vhd:44:13  */
  assign n32_o = rst ? 6'b000000 : n28_o;
  /* ../src/uart_baud_gen.vhd:43:9  */
  always @(posedge clk)
    n36_q <= n32_o;
  initial
    n36_q = 6'b000000;
  /* ../src/uart_baud_gen.vhd:43:9  */
  always @(posedge clk)
    n37_q <= n30_o;
endmodule

module uart_top
  (input  clk,
   input  rst,
   input  tx_start,
   input  [7:0] tx_data,
   input  rxd,
   output tx_busy,
   output tx_done,
   output txd,
   output [7:0] rx_data,
   output rx_valid,
   output rx_frame_err);
  wire os_tick;
  wire u_baud_os_tick;
  wire u_tx_tx;
  wire u_tx_tx_busy;
  wire u_tx_tx_done;
  wire [7:0] u_rx_rx_data;
  wire u_rx_rx_valid;
  wire u_rx_rx_frame_err;
  assign tx_busy = u_tx_tx_busy;
  assign tx_done = u_tx_tx_done;
  assign txd = u_tx_tx;
  assign rx_data = u_rx_rx_data;
  assign rx_valid = u_rx_rx_valid;
  assign rx_frame_err = u_rx_rx_frame_err;
  /* ../src/uart_top.vhd:33:12  */
  assign os_tick = u_baud_os_tick; // (signal)
  /* ../src/uart_top.vhd:37:5  */
  uart_baud_gen_25000000_31250_16 u_baud (
    .clk(clk),
    .rst(rst),
    .os_tick(u_baud_os_tick));
  /* ../src/uart_top.vhd:42:5  */
  uart_tx_8_16 u_tx (
    .clk(clk),
    .rst(rst),
    .os_tick(os_tick),
    .tx_start(tx_start),
    .tx_data(tx_data),
    .tx(u_tx_tx),
    .tx_busy(u_tx_tx_busy),
    .tx_done(u_tx_tx_done));
  /* ../src/uart_top.vhd:49:5  */
  uart_rx_8_16 u_rx (
    .clk(clk),
    .rst(rst),
    .os_tick(os_tick),
    .rx(rxd),
    .rx_data(u_rx_rx_data),
    .rx_valid(u_rx_rx_valid),
    .rx_frame_err(u_rx_rx_frame_err));
endmodule

