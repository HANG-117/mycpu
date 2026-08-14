module sht30_oled_ctrl #(
    parameter int unsigned CLK_HZ = 100_000_000,
    parameter int unsigned I2C_HZ = 100_000,
    parameter logic [6:0] OLED_ADDR = 7'h3C,
    parameter logic [6:0] SHT_ADDR  = 7'h44
)(
    input  logic              clk,
    input  logic              rst_n,

    input  logic [7:0]        duty,
    input  logic              mode_manual,

    output logic signed [15:0] temp_x10,
    output logic        [15:0] hum_x10,

    output logic              sensor_valid,
    output logic              i2c_error,

    inout  tri                i2c_sda,
    output tri                i2c_scl
);

// ==========================================================
// 共用一个I2C Master
// ==========================================================

logic       bus_start;
logic       bus_rw;
logic [6:0] bus_addr;

logic [2:0] bus_write_count;
logic [2:0] bus_read_count;

logic [7:0] bus_tx0;
logic [7:0] bus_tx1;
logic [7:0] bus_tx2;
logic [7:0] bus_tx3;

logic [7:0] bus_rx0;
logic [7:0] bus_rx1;
logic [7:0] bus_rx2;
logic [7:0] bus_rx3;
logic [7:0] bus_rx4;
logic [7:0] bus_rx5;

logic       bus_busy;
logic       bus_done;
logic       bus_ack_error;

i2c_master #(
    .CLK_HZ (CLK_HZ),
    .I2C_HZ (I2C_HZ)
)
u_i2c_master
(
    .clk         (clk),
    .rst_n       (rst_n),

    .start       (bus_start),
    .rw          (bus_rw),
    .dev_addr    (bus_addr),

    .write_count (bus_write_count),

    .tx_byte0    (bus_tx0),
    .tx_byte1    (bus_tx1),
    .tx_byte2    (bus_tx2),
    .tx_byte3    (bus_tx3),

    .read_count  (bus_read_count),

    .rx_byte0    (bus_rx0),
    .rx_byte1    (bus_rx1),
    .rx_byte2    (bus_rx2),
    .rx_byte3    (bus_rx3),
    .rx_byte4    (bus_rx4),
    .rx_byte5    (bus_rx5),

    .busy        (bus_busy),
    .done        (bus_done),
    .ack_error   (bus_ack_error),

    .i2c_sda     (i2c_sda),
    .i2c_scl     (i2c_scl)
);

// ==========================================================
// SHT30 CRC-8
//
// polynomial = 0x31
// initialization = 0xFF
// ==========================================================

function automatic logic [7:0] sht_crc2
(
    input logic [7:0] d0,
    input logic [7:0] d1
);

    int unsigned i;

    logic [7:0] c;

    begin
        c = 8'hFF;

        c = c ^ d0;

        for (i = 0; i < 8; i = i + 1)
        begin
            if (c[7])
                c = (c << 1) ^ 8'h31;
            else
                c = (c << 1);
        end

        c = c ^ d1;

        for (i = 0; i < 8; i = i + 1)
        begin
            if (c[7])
                c = (c << 1) ^ 8'h31;
            else
                c = (c << 1);
        end

        sht_crc2 = c;
    end

endfunction

// ==========================================================
// SHT30 Raw数据
// ==========================================================

logic [15:0] raw_temp;

assign raw_temp =
    {bus_rx0, bus_rx1};

logic [15:0] raw_hum;

assign raw_hum =
    {bus_rx3, bus_rx4};

// ==========================================================
// 温湿度定点换算
//
// temp_x10:
// 253 = 25.3 C
//
// hum_x10:
// 487 = 48.7 %RH
//
// 使用2^16近似65535，避免一个通用除法器。
// ==========================================================

logic [31:0] temp_mult;

assign temp_mult =
    raw_temp * 32'd1750 +
    32'd32768;

logic [31:0] hum_mult;

assign hum_mult =
    raw_hum * 32'd1000 +
    32'd32768;

logic [15:0] temp_unsigned_x10;

assign temp_unsigned_x10 =
    temp_mult[31:16];

logic [15:0] hum_calc_x10;

assign hum_calc_x10 =
    hum_mult[31:16];

logic signed [16:0] temp_calc_x10;

assign temp_calc_x10 =
    $signed(
        {1'b0, temp_unsigned_x10}
    )
    -
    17'sd450;

// ==========================================================
// OLED FONT
// 5x7 + 一列空白
// ==========================================================

function automatic logic [7:0] font_col
(
    input logic [7:0] code,
    input logic [2:0] col
);

    begin

        if (col >= 5)
        begin
            font_col = 8'h00;
        end

        else
        begin

            case (code)

                "0":
                case (col)
                    0: font_col=8'h3E;
                    1: font_col=8'h51;
                    2: font_col=8'h49;
                    3: font_col=8'h45;
                    4: font_col=8'h3E;
                    default: font_col=0;
                endcase

                "1":
                case (col)
                    0: font_col=8'h00;
                    1: font_col=8'h42;
                    2: font_col=8'h7F;
                    3: font_col=8'h40;
                    4: font_col=8'h00;
                    default: font_col=0;
                endcase

                "2":
                case (col)
                    0: font_col=8'h42;
                    1: font_col=8'h61;
                    2: font_col=8'h51;
                    3: font_col=8'h49;
                    4: font_col=8'h46;
                    default: font_col=0;
                endcase

                "3":
                case (col)
                    0: font_col=8'h21;
                    1: font_col=8'h41;
                    2: font_col=8'h45;
                    3: font_col=8'h4B;
                    4: font_col=8'h31;
                    default: font_col=0;
                endcase

                "4":
                case (col)
                    0: font_col=8'h18;
                    1: font_col=8'h14;
                    2: font_col=8'h12;
                    3: font_col=8'h7F;
                    4: font_col=8'h10;
                    default: font_col=0;
                endcase

                "5":
                case (col)
                    0: font_col=8'h27;
                    1: font_col=8'h45;
                    2: font_col=8'h45;
                    3: font_col=8'h45;
                    4: font_col=8'h39;
                    default: font_col=0;
                endcase

                "6":
                case (col)
                    0: font_col=8'h3C;
                    1: font_col=8'h4A;
                    2: font_col=8'h49;
                    3: font_col=8'h49;
                    4: font_col=8'h30;
                    default: font_col=0;
                endcase

                "7":
                case (col)
                    0: font_col=8'h01;
                    1: font_col=8'h71;
                    2: font_col=8'h09;
                    3: font_col=8'h05;
                    4: font_col=8'h03;
                    default: font_col=0;
                endcase

                "8":
                case (col)
                    0: font_col=8'h36;
                    1: font_col=8'h49;
                    2: font_col=8'h49;
                    3: font_col=8'h49;
                    4: font_col=8'h36;
                    default: font_col=0;
                endcase

                "9":
                case (col)
                    0: font_col=8'h06;
                    1: font_col=8'h49;
                    2: font_col=8'h49;
                    3: font_col=8'h29;
                    4: font_col=8'h1E;
                    default: font_col=0;
                endcase


                "T":
                case (col)
                    0: font_col=8'h01;
                    1: font_col=8'h01;
                    2: font_col=8'h7F;
                    3: font_col=8'h01;
                    4: font_col=8'h01;
                    default: font_col=0;
                endcase

                "E":
                case (col)
                    0: font_col=8'h7F;
                    1: font_col=8'h49;
                    2: font_col=8'h49;
                    3: font_col=8'h49;
                    4: font_col=8'h41;
                    default: font_col=0;
                endcase

                "M":
                case (col)
                    0: font_col=8'h7F;
                    1: font_col=8'h02;
                    2: font_col=8'h0C;
                    3: font_col=8'h02;
                    4: font_col=8'h7F;
                    default: font_col=0;
                endcase

                "P":
                case (col)
                    0: font_col=8'h7F;
                    1: font_col=8'h09;
                    2: font_col=8'h09;
                    3: font_col=8'h09;
                    4: font_col=8'h06;
                    default: font_col=0;
                endcase

                "H":
                case (col)
                    0: font_col=8'h7F;
                    1: font_col=8'h08;
                    2: font_col=8'h08;
                    3: font_col=8'h08;
                    4: font_col=8'h7F;
                    default: font_col=0;
                endcase

                "U":
                case (col)
                    0: font_col=8'h3F;
                    1: font_col=8'h40;
                    2: font_col=8'h40;
                    3: font_col=8'h40;
                    4: font_col=8'h3F;
                    default: font_col=0;
                endcase

                "F":
                case (col)
                    0: font_col=8'h7F;
                    1: font_col=8'h09;
                    2: font_col=8'h09;
                    3: font_col=8'h01;
                    4: font_col=8'h01;
                    default: font_col=0;
                endcase

                "A":
                case (col)
                    0: font_col=8'h7E;
                    1: font_col=8'h11;
                    2: font_col=8'h11;
                    3: font_col=8'h11;
                    4: font_col=8'h7E;
                    default: font_col=0;
                endcase

                "N":
                case (col)
                    0: font_col=8'h7F;
                    1: font_col=8'h02;
                    2: font_col=8'h04;
                    3: font_col=8'h08;
                    4: font_col=8'h7F;
                    default: font_col=0;
                endcase

                "C":
                case (col)
                    0: font_col=8'h3E;
                    1: font_col=8'h41;
                    2: font_col=8'h41;
                    3: font_col=8'h41;
                    4: font_col=8'h22;
                    default: font_col=0;
                endcase

                "O":
                case (col)
                    0: font_col=8'h3E;
                    1: font_col=8'h41;
                    2: font_col=8'h41;
                    3: font_col=8'h41;
                    4: font_col=8'h3E;
                    default: font_col=0;
                endcase

                "D":
                case (col)
                    0: font_col=8'h7F;
                    1: font_col=8'h41;
                    2: font_col=8'h41;
                    3: font_col=8'h22;
                    4: font_col=8'h1C;
                    default: font_col=0;
                endcase

                "L":
                case (col)
                    0: font_col=8'h7F;
                    1: font_col=8'h40;
                    2: font_col=8'h40;
                    3: font_col=8'h40;
                    4: font_col=8'h40;
                    default: font_col=0;
                endcase

                ":":
                case (col)
                    0: font_col=8'h00;
                    1: font_col=8'h36;
                    2: font_col=8'h36;
                    3: font_col=8'h00;
                    4: font_col=8'h00;
                    default: font_col=0;
                endcase

                ".":
                case (col)
                    0: font_col=8'h00;
                    1: font_col=8'h60;
                    2: font_col=8'h60;
                    3: font_col=8'h00;
                    4: font_col=8'h00;
                    default: font_col=0;
                endcase

                "%":
                case (col)
                    0: font_col=8'h62;
                    1: font_col=8'h64;
                    2: font_col=8'h08;
                    3: font_col=8'h13;
                    4: font_col=8'h23;
                    default: font_col=0;
                endcase

                "-":
                case (col)
                    0: font_col=8'h08;
                    1: font_col=8'h08;
                    2: font_col=8'h08;
                    3: font_col=8'h08;
                    4: font_col=8'h08;
                    default: font_col=0;
                endcase

                default:
                    font_col = 8'h00;

            endcase
        end
    end

endfunction

// ==========================================================
// 生成OLED显示字符
//
// line0:
// TEMP: 25.3C
//
// line1:
// HUM : 048.7%
//
// line2:
// FAN : 020%
// ==========================================================

function automatic logic [7:0] display_char
(
    input logic [1:0] line,
    input logic [3:0] idx,

    input logic signed [15:0] t10,
    input logic [15:0] h10,
    input logic [7:0] fduty
);

    int ta;
    int tw;
    int hd;
    int fi;

    begin

        if (t10 < 0)
            ta = -t10;
        else
            ta = t10;

        if (ta > 999)
            ta = 999;

        tw = ta / 10;

        if (h10 > 1000)
            hd = 1000;
        else
            hd = h10;

        if (fduty > 100)
            fi = 100;
        else
            fi = fduty;

        case (line)

            // ==================================================
            // TEMP
            // ==================================================

            2'd0:
            begin
                case (idx)

                    0:
                        display_char = "T";

                    1:
                        display_char = "E";

                    2:
                        display_char = "M";

                    3:
                        display_char = "P";

                    4:
                        display_char = ":";

                    5:
                        display_char = " ";

                    6:
                        display_char =
                            (t10 < 0) ?
                            "-" :
                            " ";

                    7:
                        display_char =
                            8'h30 +
                            ((tw / 10) % 10);

                    8:
                        display_char =
                            8'h30 +
                            (tw % 10);

                    9:
                        display_char = ".";

                    10:
                        display_char =
                            8'h30 +
                            (ta % 10);

                    11:
                        display_char = "C";

                    default:
                        display_char = " ";

                endcase
            end

            // ==================================================
            // HUM
            // ==================================================

            2'd1:
            begin
                case (idx)

                    0:
                        display_char = "H";

                    1:
                        display_char = "U";

                    2:
                        display_char = "M";

                    3:
                        display_char = " ";

                    4:
                        display_char = ":";

                    5:
                        display_char = " ";

                    6:
                        display_char =
                            8'h30 +
                            ((hd / 1000) % 10);

                    7:
                        display_char =
                            8'h30 +
                            ((hd / 100) % 10);

                    8:
                        display_char =
                            8'h30 +
                            ((hd / 10) % 10);

                    9:
                        display_char = ".";

                    10:
                        display_char =
                            8'h30 +
                            (hd % 10);

                    11:
                        display_char = "%";

                    default:
                        display_char = " ";

                endcase
            end

            // ==================================================
            // FAN
            // ==================================================

            default:
            begin
                case (idx)

                    0:
                        display_char = "F";

                    1:
                        display_char = "A";

                    2:
                        display_char = "N";

                    3:
                        display_char = " ";

                    4:
                        display_char = ":";

                    5:
                        display_char = " ";

                    6:
                        display_char =
                            8'h30 +
                            ((fi / 100) % 10);

                    7:
                        display_char =
                            8'h30 +
                            ((fi / 10) % 10);

                    8:
                        display_char =
                            8'h30 +
                            (fi % 10);

                    9:
                        display_char = "%";

                    10:
                        display_char = " ";

                    11:
                        display_char = " ";

                    default:
                        display_char = " ";

                endcase
            end

        endcase

    end

endfunction

// ==========================================================
// 控制状态机
// ==========================================================

localparam logic [5:0]

    S_POWER_WAIT       = 6'd0,

    S_OLED_INIT_PREP   = 6'd1,
    S_OLED_INIT_NEXT   = 6'd2,

    S_CLEAR_POS_PREP   = 6'd3,
    S_CLEAR_POS_DONE   = 6'd4,

    S_CLEAR_BYTE_PREP  = 6'd5,
    S_CLEAR_BYTE_DONE  = 6'd6,

    S_DISPLAY_ON_PREP  = 6'd7,

    S_MEAS_CMD_PREP    = 6'd8,
    S_MEAS_CMD_DONE    = 6'd9,

    S_MEAS_WAIT        = 6'd10,

    S_MEAS_READ_PREP   = 6'd11,
    S_MEAS_PROCESS     = 6'd12,

    S_DRAW_POS_PREP    = 6'd13,
    S_DRAW_POS_DONE    = 6'd14,

    S_DRAW_BYTE_PREP   = 6'd15,
    S_DRAW_BYTE_DONE   = 6'd16,

    S_PERIOD_WAIT      = 6'd17,

    S_FORMAT_WAIT      = 6'd18,
    S_FORMAT_INIT      = 6'd19,
    S_FORMAT_TEMP_100  = 6'd20,
    S_FORMAT_TEMP_10   = 6'd21,
    S_FORMAT_HUM_1000  = 6'd22,
    S_FORMAT_HUM_100   = 6'd23,
    S_FORMAT_HUM_10    = 6'd24,
    S_FORMAT_DUTY_100  = 6'd25,
    S_FORMAT_DUTY_10   = 6'd26,
    S_FORMAT_WRITE     = 6'd27,

    S_BUS_START        = 6'd28,
    S_BUS_WAIT         = 6'd29;

logic [5:0] state;
logic [5:0] return_state;

// ==========================================================
// 时间
// ==========================================================

// OLED上电后等100ms
localparam int unsigned POWER_WAIT_CYCLES =
    CLK_HZ / 10;

// SHT30高重复性测量等待20ms
localparam int unsigned MEAS_WAIT_CYCLES =
    CLK_HZ / 50;

// 每约1秒采集一次
localparam int unsigned PERIOD_CYCLES =
    CLK_HZ;

logic [31:0] wait_cnt;

// ==========================================================
// OLED相关计数
// ==========================================================

logic [4:0] init_index;

logic [2:0] clear_page;
logic [7:0] clear_col;

logic [1:0] draw_line;
logic [3:0] char_index;
logic [2:0] glyph_col;

// ==========================================================
// OLED显示缓存
//
// SHT30每秒只采样一次，先用多拍状态机把数值格式化为
// ASCII字符；真正刷OLED时只做寄存器查表，避免单周期除法链。
// ==========================================================

logic [7:0] display_buf [0:47];

logic        fmt_valid_sample;
logic        fmt_temp_negative;
logic [15:0] fmt_work;

logic [3:0] temp_100_digit;
logic [3:0] temp_10_digit;
logic [3:0] temp_1_digit;

logic [3:0] hum_1000_digit;
logic [3:0] hum_100_digit;
logic [3:0] hum_10_digit;
logic [3:0] hum_1_digit;

logic [3:0] duty_100_digit;
logic [3:0] duty_10_digit;
logic [3:0] duty_1_digit;

int unsigned display_i;

logic [5:0] draw_buf_index;

assign draw_buf_index =
    (draw_line == 2'd0) ?
    {2'd0, char_index} :
    (
        (draw_line == 2'd1) ?
        (6'd12 + {2'd0, char_index}) :
        (
            (draw_line == 2'd2) ?
            (6'd24 + {2'd0, char_index}) :
            (6'd36 + {2'd0, char_index})
        )
    );

logic [7:0] draw_char;

assign draw_char =
    (char_index <= 4'd11) ?
    display_buf[draw_buf_index] :
    " ";

// ==========================================================
// 主状态机
// ==========================================================

always_ff @(posedge clk)
begin

    if (!rst_n)
    begin

        bus_start       <= 1'b0;

        bus_rw          <= 1'b0;
        bus_addr        <= OLED_ADDR;

        bus_write_count <= 3'd0;
        bus_read_count  <= 3'd0;

        bus_tx0         <= 8'd0;
        bus_tx1         <= 8'd0;
        bus_tx2         <= 8'd0;
        bus_tx3         <= 8'd0;

        temp_x10        <= 16'sd0;
        hum_x10         <= 16'd0;

        sensor_valid    <= 1'b0;

        i2c_error       <= 1'b0;

        wait_cnt        <= 32'd0;

        init_index      <= 5'd0;

        clear_page      <= 3'd0;
        clear_col       <= 8'd0;

        draw_line       <= 2'd0;

        char_index      <= 4'd0;
        glyph_col       <= 3'd0;

        fmt_valid_sample <= 1'b0;
        fmt_temp_negative <= 1'b0;
        fmt_work <= 16'd0;

        temp_100_digit <= 4'd0;
        temp_10_digit  <= 4'd0;
        temp_1_digit   <= 4'd0;

        hum_1000_digit <= 4'd0;
        hum_100_digit  <= 4'd0;
        hum_10_digit   <= 4'd0;
        hum_1_digit    <= 4'd0;

        duty_100_digit <= 4'd1;
        duty_10_digit  <= 4'd0;
        duty_1_digit   <= 4'd0;

        for (display_i = 0; display_i < 48; display_i = display_i + 1)
        begin
            display_buf[display_i] <= " ";
        end

        display_buf[0]  <= "T";
        display_buf[1]  <= "E";
        display_buf[2]  <= "M";
        display_buf[3]  <= "P";
        display_buf[4]  <= ":";
        display_buf[5]  <= " ";
        display_buf[6]  <= " ";
        display_buf[7]  <= "-";
        display_buf[8]  <= "-";
        display_buf[9]  <= ".";
        display_buf[10] <= "-";
        display_buf[11] <= "C";

        display_buf[12] <= "H";
        display_buf[13] <= "U";
        display_buf[14] <= "M";
        display_buf[15] <= " ";
        display_buf[16] <= ":";
        display_buf[17] <= " ";
        display_buf[18] <= "-";
        display_buf[19] <= "-";
        display_buf[20] <= "-";
        display_buf[21] <= ".";
        display_buf[22] <= "-";
        display_buf[23] <= "%";

        display_buf[24] <= "F";
        display_buf[25] <= "A";
        display_buf[26] <= "N";
        display_buf[27] <= " ";
        display_buf[28] <= ":";
        display_buf[29] <= " ";
        display_buf[30] <= "1";
        display_buf[31] <= "0";
        display_buf[32] <= "0";
        display_buf[33] <= "%";
        display_buf[34] <= " ";
        display_buf[35] <= " ";

        display_buf[36] <= "M";
        display_buf[37] <= "O";
        display_buf[38] <= "D";
        display_buf[39] <= "E";
        display_buf[40] <= ":";
        display_buf[41] <= " ";
        display_buf[42] <= "A";
        display_buf[43] <= "U";
        display_buf[44] <= "T";
        display_buf[45] <= "O";
        display_buf[46] <= " ";
        display_buf[47] <= " ";

        state           <= S_POWER_WAIT;
        return_state    <= S_POWER_WAIT;
    end

    else
    begin

        // start默认只有一个clk
        bus_start <= 1'b0;

        case (state)

            // ==================================================
            // POWER WAIT
            // ==================================================

            S_POWER_WAIT:
            begin

                if (
                    wait_cnt >=
                    POWER_WAIT_CYCLES - 1
                )
                begin
                    wait_cnt <= 32'd0;

                    init_index <= 5'd0;

                    state <= S_OLED_INIT_PREP;
                end

                else
                begin
                    wait_cnt <=
                        wait_cnt + 1'b1;
                end
            end

            // ==================================================
            // OLED INIT
            // ==================================================

            S_OLED_INIT_PREP:
            begin

                bus_rw         <= 1'b0;
                bus_addr       <= OLED_ADDR;

                bus_read_count <= 3'd0;

                bus_tx0 <= 8'h00;
                bus_tx1 <= 8'h00;
                bus_tx2 <= 8'h00;
                bus_tx3 <= 8'h00;

                case (init_index)

                    0:
                    begin
                        bus_write_count <= 2;
                        bus_tx1 <= 8'hAE;
                    end

                    1:
                    begin
                        bus_write_count <= 3;
                        bus_tx1 <= 8'hD5;
                        bus_tx2 <= 8'h80;
                    end

                    2:
                    begin
                        bus_write_count <= 3;
                        bus_tx1 <= 8'hA8;
                        bus_tx2 <= 8'h3F;
                    end

                    3:
                    begin
                        bus_write_count <= 3;
                        bus_tx1 <= 8'hD3;
                        bus_tx2 <= 8'h00;
                    end

                    4:
                    begin
                        bus_write_count <= 2;
                        bus_tx1 <= 8'h40;
                    end

                    5:
                    begin
                        bus_write_count <= 3;
                        bus_tx1 <= 8'h8D;
                        bus_tx2 <= 8'h14;
                    end

                    6:
                    begin
                        bus_write_count <= 3;
                        bus_tx1 <= 8'h20;
                        bus_tx2 <= 8'h02;
                    end

                    7:
                    begin
                        bus_write_count <= 2;
                        bus_tx1 <= 8'hA1;
                    end

                    8:
                    begin
                        bus_write_count <= 2;
                        bus_tx1 <= 8'hC8;
                    end

                    9:
                    begin
                        bus_write_count <= 3;
                        bus_tx1 <= 8'hDA;
                        bus_tx2 <= 8'h12;
                    end

                    10:
                    begin
                        bus_write_count <= 3;
                        bus_tx1 <= 8'h81;
                        bus_tx2 <= 8'hCF;
                    end

                    11:
                    begin
                        bus_write_count <= 3;
                        bus_tx1 <= 8'hD9;
                        bus_tx2 <= 8'hF1;
                    end

                    12:
                    begin
                        bus_write_count <= 3;
                        bus_tx1 <= 8'hDB;
                        bus_tx2 <= 8'h40;
                    end

                    13:
                    begin
                        bus_write_count <= 2;
                        bus_tx1 <= 8'hA4;
                    end

                    default:
                    begin
                        bus_write_count <= 2;
                        bus_tx1 <= 8'hA6;
                    end

                endcase

                return_state <=
                    S_OLED_INIT_NEXT;

                state <= S_BUS_START;
            end

            S_OLED_INIT_NEXT:
            begin

                if (bus_ack_error)
                    i2c_error <= 1'b1;

                if (init_index >= 14)
                begin
                    clear_page <= 3'd0;

                    state <=
                        S_CLEAR_POS_PREP;
                end

                else
                begin
                    init_index <=
                        init_index + 1'b1;

                    state <=
                        S_OLED_INIT_PREP;
                end
            end

            // ==================================================
            // OLED CLEAR
            // ==================================================

            S_CLEAR_POS_PREP:
            begin

                bus_rw          <= 1'b0;
                bus_addr        <= OLED_ADDR;

                bus_write_count <= 3'd4;
                bus_read_count  <= 3'd0;

                bus_tx0 <= 8'h00;

                bus_tx1 <=
                    8'hB0 |
                    {5'b00000, clear_page};

                bus_tx2 <= 8'h00;
                bus_tx3 <= 8'h10;

                return_state <=
                    S_CLEAR_POS_DONE;

                state <= S_BUS_START;
            end

            S_CLEAR_POS_DONE:
            begin

                if (bus_ack_error)
                    i2c_error <= 1'b1;

                clear_col <= 8'd0;

                state <=
                    S_CLEAR_BYTE_PREP;
            end

            S_CLEAR_BYTE_PREP:
            begin

                bus_rw          <= 1'b0;
                bus_addr        <= OLED_ADDR;

                bus_write_count <= 3'd2;
                bus_read_count  <= 3'd0;

                bus_tx0 <= 8'h40;
                bus_tx1 <= 8'h00;

                return_state <=
                    S_CLEAR_BYTE_DONE;

                state <= S_BUS_START;
            end

            S_CLEAR_BYTE_DONE:
            begin

                if (bus_ack_error)
                    i2c_error <= 1'b1;

                if (clear_col >= 127)
                begin

                    if (clear_page >= 7)
                    begin
                        state <=
                            S_DISPLAY_ON_PREP;
                    end

                    else
                    begin
                        clear_page <=
                            clear_page + 1'b1;

                        state <=
                            S_CLEAR_POS_PREP;
                    end
                end

                else
                begin
                    clear_col <=
                        clear_col + 1'b1;

                    state <=
                        S_CLEAR_BYTE_PREP;
                end
            end

            // ==================================================
            // OLED DISPLAY ON
            // ==================================================

            S_DISPLAY_ON_PREP:
            begin

                bus_rw          <= 1'b0;
                bus_addr        <= OLED_ADDR;

                bus_write_count <= 3'd2;
                bus_read_count  <= 3'd0;

                bus_tx0 <= 8'h00;
                bus_tx1 <= 8'hAF;

                return_state <=
                    S_MEAS_CMD_PREP;

                state <= S_BUS_START;
            end

            // ==================================================
            // SHT30
            //
            // High repeatability
            // Clock stretching disabled
            //
            // command 24 00
            // ==================================================

            S_MEAS_CMD_PREP:
            begin

                bus_rw   <= 1'b0;
                bus_addr <= SHT_ADDR;

                bus_write_count <= 3'd2;
                bus_read_count  <= 3'd0;

                bus_tx0 <= 8'h24;
                bus_tx1 <= 8'h00;

                return_state <=
                    S_MEAS_CMD_DONE;

                state <= S_BUS_START;
            end

            S_MEAS_CMD_DONE:
            begin

                if (bus_ack_error)
                begin
                    i2c_error <= 1'b1;

                    sensor_valid <= 1'b0;
                end

                wait_cnt <= 32'd0;

                state <= S_MEAS_WAIT;
            end

            // ==================================================
            // WAIT 20ms
            // ==================================================

            S_MEAS_WAIT:
            begin

                if (
                    wait_cnt >=
                    MEAS_WAIT_CYCLES - 1
                )
                begin
                    wait_cnt <= 32'd0;

                    state <=
                        S_MEAS_READ_PREP;
                end

                else
                begin
                    wait_cnt <=
                        wait_cnt + 1'b1;
                end
            end

            // ==================================================
            // READ 6 BYTE
            //
            // T_MSB
            // T_LSB
            // T_CRC
            // RH_MSB
            // RH_LSB
            // RH_CRC
            // ==================================================

            S_MEAS_READ_PREP:
            begin

                bus_rw <= 1'b1;

                bus_addr <= SHT_ADDR;

                bus_write_count <= 3'd0;
                bus_read_count  <= 3'd6;

                return_state <=
                    S_MEAS_PROCESS;

                state <= S_BUS_START;
            end

            // ==================================================
            // PROCESS SENSOR RESULT
            // ==================================================

            S_MEAS_PROCESS:
            begin

                if (bus_ack_error)
                begin
                    i2c_error <= 1'b1;

                    sensor_valid <= 1'b0;
                end

                else if (
                    (
                        sht_crc2(
                            bus_rx0,
                            bus_rx1
                        )
                        ==
                        bus_rx2
                    )
                    &&
                    (
                        sht_crc2(
                            bus_rx3,
                            bus_rx4
                        )
                        ==
                        bus_rx5
                    )
                )
                begin

                    temp_x10 <=
                        temp_calc_x10[15:0];

                    if (
                        hum_calc_x10 >
                        1000
                    )
                    begin
                        hum_x10 <= 16'd1000;
                    end

                    else
                    begin
                        hum_x10 <=
                            hum_calc_x10;
                    end

                    sensor_valid <= 1'b1;
                end

                else
                begin
                    // CRC错误
                    i2c_error <= 1'b1;

                    sensor_valid <= 1'b0;
                end

                state <=
                    S_FORMAT_WAIT;
            end

            // ==================================================
            // FORMAT OLED TEXT
            // ==================================================

            S_FORMAT_WAIT:
            begin
                state <=
                    S_FORMAT_INIT;
            end

            S_FORMAT_INIT:
            begin
                fmt_valid_sample <= sensor_valid;
                fmt_temp_negative <= (temp_x10 < 16'sd0);

                temp_100_digit <= 4'd0;
                temp_10_digit  <= 4'd0;
                temp_1_digit   <= 4'd0;

                hum_1000_digit <= 4'd0;
                hum_100_digit  <= 4'd0;
                hum_10_digit   <= 4'd0;
                hum_1_digit    <= 4'd0;

                duty_100_digit <= 4'd0;
                duty_10_digit  <= 4'd0;
                duty_1_digit   <= 4'd0;

                if (!sensor_valid)
                begin
                    if (duty > 8'd100)
                        fmt_work <= 16'd100;
                    else
                        fmt_work <= {8'd0, duty};

                    state <=
                        S_FORMAT_DUTY_100;
                end

                else
                begin
                    if (temp_x10 < 16'sd0)
                    begin
                        if (temp_x10 <= -16'sd999)
                            fmt_work <= 16'd999;
                        else
                            fmt_work <= 16'd0 - temp_x10[15:0];
                    end

                    else if (temp_x10 > 16'sd999)
                    begin
                        fmt_work <= 16'd999;
                    end

                    else
                    begin
                        fmt_work <= temp_x10[15:0];
                    end

                    state <=
                        S_FORMAT_TEMP_100;
                end
            end

            S_FORMAT_TEMP_100:
            begin
                if (fmt_work >= 16'd100)
                begin
                    fmt_work <=
                        fmt_work - 16'd100;

                    temp_100_digit <=
                        temp_100_digit + 1'b1;
                end

                else
                begin
                    state <=
                        S_FORMAT_TEMP_10;
                end
            end

            S_FORMAT_TEMP_10:
            begin
                if (fmt_work >= 16'd10)
                begin
                    fmt_work <=
                        fmt_work - 16'd10;

                    temp_10_digit <=
                        temp_10_digit + 1'b1;
                end

                else
                begin
                    temp_1_digit <= fmt_work[3:0];

                    if (hum_x10 > 16'd1000)
                        fmt_work <= 16'd1000;
                    else
                        fmt_work <= hum_x10;

                    state <=
                        S_FORMAT_HUM_1000;
                end
            end

            S_FORMAT_HUM_1000:
            begin
                if (fmt_work >= 16'd1000)
                begin
                    fmt_work <=
                        fmt_work - 16'd1000;

                    hum_1000_digit <=
                        hum_1000_digit + 1'b1;
                end

                else
                begin
                    state <=
                        S_FORMAT_HUM_100;
                end
            end

            S_FORMAT_HUM_100:
            begin
                if (fmt_work >= 16'd100)
                begin
                    fmt_work <=
                        fmt_work - 16'd100;

                    hum_100_digit <=
                        hum_100_digit + 1'b1;
                end

                else
                begin
                    state <=
                        S_FORMAT_HUM_10;
                end
            end

            S_FORMAT_HUM_10:
            begin
                if (fmt_work >= 16'd10)
                begin
                    fmt_work <=
                        fmt_work - 16'd10;

                    hum_10_digit <=
                        hum_10_digit + 1'b1;
                end

                else
                begin
                    hum_1_digit <= fmt_work[3:0];

                    if (duty > 8'd100)
                        fmt_work <= 16'd100;
                    else
                        fmt_work <= {8'd0, duty};

                    state <=
                        S_FORMAT_DUTY_100;
                end
            end

            S_FORMAT_DUTY_100:
            begin
                if (fmt_work >= 16'd100)
                begin
                    fmt_work <=
                        fmt_work - 16'd100;

                    duty_100_digit <=
                        duty_100_digit + 1'b1;
                end

                else
                begin
                    state <=
                        S_FORMAT_DUTY_10;
                end
            end

            S_FORMAT_DUTY_10:
            begin
                if (fmt_work >= 16'd10)
                begin
                    fmt_work <=
                        fmt_work - 16'd10;

                    duty_10_digit <=
                        duty_10_digit + 1'b1;
                end

                else
                begin
                    duty_1_digit <= fmt_work[3:0];

                    state <=
                        S_FORMAT_WRITE;
                end
            end

            S_FORMAT_WRITE:
            begin
                display_buf[0]  <= "T";
                display_buf[1]  <= "E";
                display_buf[2]  <= "M";
                display_buf[3]  <= "P";
                display_buf[4]  <= ":";
                display_buf[5]  <= " ";
                display_buf[9]  <= ".";
                display_buf[11] <= "C";

                display_buf[12] <= "H";
                display_buf[13] <= "U";
                display_buf[14] <= "M";
                display_buf[15] <= " ";
                display_buf[16] <= ":";
                display_buf[17] <= " ";
                display_buf[21] <= ".";
                display_buf[23] <= "%";

                display_buf[24] <= "F";
                display_buf[25] <= "A";
                display_buf[26] <= "N";
                display_buf[27] <= " ";
                display_buf[28] <= ":";
                display_buf[29] <= " ";
                display_buf[33] <= "%";
                display_buf[34] <= " ";
                display_buf[35] <= " ";

                display_buf[36] <= "M";
                display_buf[37] <= "O";
                display_buf[38] <= "D";
                display_buf[39] <= "E";
                display_buf[40] <= ":";
                display_buf[41] <= " ";

                if (mode_manual)
                begin
                    display_buf[42] <= "M";
                    display_buf[43] <= "A";
                    display_buf[44] <= "N";
                    display_buf[45] <= "U";
                    display_buf[46] <= "A";
                    display_buf[47] <= "L";
                end

                else
                begin
                    display_buf[42] <= "A";
                    display_buf[43] <= "U";
                    display_buf[44] <= "T";
                    display_buf[45] <= "O";
                    display_buf[46] <= " ";
                    display_buf[47] <= " ";
                end

                if (fmt_valid_sample)
                begin
                    display_buf[6]  <= fmt_temp_negative ? "-" : " ";
                    display_buf[7]  <= 8'h30 + {4'd0, temp_100_digit};
                    display_buf[8]  <= 8'h30 + {4'd0, temp_10_digit};
                    display_buf[10] <= 8'h30 + {4'd0, temp_1_digit};

                    display_buf[18] <= 8'h30 + {4'd0, hum_1000_digit};
                    display_buf[19] <= 8'h30 + {4'd0, hum_100_digit};
                    display_buf[20] <= 8'h30 + {4'd0, hum_10_digit};
                    display_buf[22] <= 8'h30 + {4'd0, hum_1_digit};
                end

                else
                begin
                    display_buf[6]  <= " ";
                    display_buf[7]  <= "-";
                    display_buf[8]  <= "-";
                    display_buf[10] <= "-";

                    display_buf[18] <= "-";
                    display_buf[19] <= "-";
                    display_buf[20] <= "-";
                    display_buf[22] <= "-";
                end

                display_buf[30] <= 8'h30 + {4'd0, duty_100_digit};
                display_buf[31] <= 8'h30 + {4'd0, duty_10_digit};
                display_buf[32] <= 8'h30 + {4'd0, duty_1_digit};

                draw_line <= 2'd0;

                char_index <= 4'd0;
                glyph_col  <= 3'd0;

                state <=
                    S_DRAW_POS_PREP;
            end

            // ==================================================
            // OLED 三行显示
            //
            // Page1 TEMP
            // Page3 HUM
            // Page5 FAN
            // Page7 MODE
            //
            // Column 28开始
            // ==================================================

            S_DRAW_POS_PREP:
            begin

                bus_rw <= 1'b0;

                bus_addr <= OLED_ADDR;

                bus_write_count <= 3'd4;
                bus_read_count  <= 3'd0;

                bus_tx0 <= 8'h00;

                case (draw_line)

                    2'd0:
                        bus_tx1 <= 8'hB1;

                    2'd1:
                        bus_tx1 <= 8'hB3;

                    2'd2:
                        bus_tx1 <= 8'hB5;

                    default:
                        bus_tx1 <= 8'hB7;

                endcase

                // column = 28 = 0x1C
                bus_tx2 <= 8'h0C;
                bus_tx3 <= 8'h11;

                return_state <=
                    S_DRAW_POS_DONE;

                state <= S_BUS_START;
            end

            S_DRAW_POS_DONE:
            begin

                char_index <= 4'd0;

                glyph_col <= 3'd0;

                state <=
                    S_DRAW_BYTE_PREP;
            end

            S_DRAW_BYTE_PREP:
            begin

                bus_rw <= 1'b0;

                bus_addr <= OLED_ADDR;

                bus_write_count <= 3'd2;
                bus_read_count  <= 3'd0;

                bus_tx0 <= 8'h40;

                bus_tx1 <=
                    font_col
                    (
                        draw_char,

                        glyph_col
                    );

                return_state <=
                    S_DRAW_BYTE_DONE;

                state <= S_BUS_START;
            end

            S_DRAW_BYTE_DONE:
            begin

                if (bus_ack_error)
                    i2c_error <= 1'b1;

                if (glyph_col >= 5)
                begin

                    glyph_col <= 3'd0;

                    if (char_index >= 11)
                    begin

                        char_index <= 4'd0;

                        if (draw_line >= 3)
                        begin
                            wait_cnt <= 32'd0;

                            state <=
                                S_PERIOD_WAIT;
                        end

                        else
                        begin
                            draw_line <=
                                draw_line + 1'b1;

                            state <=
                                S_DRAW_POS_PREP;
                        end
                    end

                    else
                    begin
                        char_index <=
                            char_index + 1'b1;

                        state <=
                            S_DRAW_BYTE_PREP;
                    end
                end

                else
                begin
                    glyph_col <=
                        glyph_col + 1'b1;

                    state <=
                        S_DRAW_BYTE_PREP;
                end
            end

            // ==================================================
            // WAIT 1 SECOND
            // ==================================================

            S_PERIOD_WAIT:
            begin

                if (
                    wait_cnt >=
                    PERIOD_CYCLES - 1
                )
                begin
                    wait_cnt <= 32'd0;

                    state <=
                        S_MEAS_CMD_PREP;
                end

                else
                begin
                    wait_cnt <=
                        wait_cnt + 1'b1;
                end
            end

            // ==================================================
            // BUS START
            // ==================================================

            S_BUS_START:
            begin

                if (!bus_busy)
                begin
                    bus_start <= 1'b1;

                    state <=
                        S_BUS_WAIT;
                end
            end

            // ==================================================
            // BUS WAIT
            // ==================================================

            S_BUS_WAIT:
            begin

                if (bus_done)
                begin
                    state <=
                        return_state;
                end
            end

            default:
            begin
                state <=
                    S_POWER_WAIT;
            end

        endcase
    end

end

endmodule
