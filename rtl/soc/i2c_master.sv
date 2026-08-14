module i2c_master #(
    parameter int unsigned CLK_HZ = 100_000_000,
    parameter int unsigned I2C_HZ = 100_000
)(
    input  logic       clk,
    input  logic       rst_n,

    // start拉高一个clk周期启动一次事务
    input  logic       start,
    input  logic       rw,          // 0=write, 1=read
    input  logic [6:0] dev_addr,

    // 写事务：地址之后发送0~4个字节
    input  logic [2:0] write_count,
    input  logic [7:0] tx_byte0,
    input  logic [7:0] tx_byte1,
    input  logic [7:0] tx_byte2,
    input  logic [7:0] tx_byte3,

    // 读事务：读取1~6个字节
    input  logic [2:0] read_count,

    output logic [7:0] rx_byte0,
    output logic [7:0] rx_byte1,
    output logic [7:0] rx_byte2,
    output logic [7:0] rx_byte3,
    output logic [7:0] rx_byte4,
    output logic [7:0] rx_byte5,

    output logic       busy,
    output logic       done,
    output logic       ack_error,

    inout  tri         i2c_sda,
    output tri         i2c_scl
);

localparam int unsigned HALF_PERIOD =
    CLK_HZ / (I2C_HZ * 2);

// ==========================================================
// I2C开漏结构
// 只主动拉低，高电平由总线上拉产生
// ==========================================================

logic sda_low;
logic scl_low;

assign i2c_sda = sda_low ? 1'b0 : 1'bz;
assign i2c_scl = scl_low ? 1'b0 : 1'bz;

logic sda_in;

assign sda_in = i2c_sda;

logic [31:0] div_cnt;

// ==========================================================
// 状态定义
// ==========================================================

localparam logic [4:0]
    ST_IDLE          = 5'd0,
    ST_START_PULL    = 5'd1,
    ST_START_SCLLOW  = 5'd2,
    ST_BIT_HIGH      = 5'd3,
    ST_BIT_END       = 5'd4,
    ST_ACK_HIGH      = 5'd5,
    ST_ACK_END       = 5'd6,
    ST_READ_HIGH     = 5'd7,
    ST_READ_END      = 5'd8,
    ST_MACK_HIGH     = 5'd9,
    ST_MACK_END      = 5'd10,
    ST_STOP_PREP     = 5'd11,
    ST_STOP_SCLHIGH  = 5'd12,
    ST_STOP_SDAHIGH  = 5'd13;

logic [4:0] state;

logic       op_rw;
logic [2:0] op_write_count;
logic [2:0] op_read_count;

logic [7:0] w0;
logic [7:0] w1;
logic [7:0] w2;
logic [7:0] w3;

logic [7:0] current_byte;
logic [2:0] bit_index;

// 0=地址；1=byte0已发送；2=byte1已发送...
logic [2:0] tx_stage;

logic [2:0] read_pos;
logic [7:0] rx_shift;

always_ff @(posedge clk)
begin
    if (!rst_n)
    begin
        div_cnt        <= 32'd0;
        state          <= ST_IDLE;

        sda_low        <= 1'b0;
        scl_low        <= 1'b0;

        busy           <= 1'b0;
        done           <= 1'b0;
        ack_error      <= 1'b0;

        op_rw          <= 1'b0;
        op_write_count <= 3'd0;
        op_read_count  <= 3'd0;

        w0             <= 8'd0;
        w1             <= 8'd0;
        w2             <= 8'd0;
        w3             <= 8'd0;

        current_byte   <= 8'd0;
        bit_index      <= 3'd7;
        tx_stage       <= 3'd0;

        read_pos       <= 3'd0;
        rx_shift       <= 8'd0;

        rx_byte0       <= 8'd0;
        rx_byte1       <= 8'd0;
        rx_byte2       <= 8'd0;
        rx_byte3       <= 8'd0;
        rx_byte4       <= 8'd0;
        rx_byte5       <= 8'd0;
    end

    else
    begin
        done <= 1'b0;

        // ==================================================
        // 空闲
        // ==================================================

        if (!busy)
        begin
            div_cnt <= 32'd0;

            sda_low <= 1'b0;
            scl_low <= 1'b0;

            if (start)
            begin
                busy      <= 1'b1;
                ack_error <= 1'b0;

                op_rw          <= rw;
                op_write_count <= write_count;
                op_read_count  <= read_count;

                w0 <= tx_byte0;
                w1 <= tx_byte1;
                w2 <= tx_byte2;
                w3 <= tx_byte3;

                current_byte <= {dev_addr, rw};

                bit_index <= 3'd7;
                tx_stage  <= 3'd0;

                read_pos <= 3'd0;
                rx_shift <= 8'd0;

                state <= ST_START_PULL;
            end
        end

        // ==================================================
        // 运行
        // ==================================================

        else
        begin
            if (div_cnt >= HALF_PERIOD - 1)
            begin
                div_cnt <= 32'd0;

                case (state)

                    // START:
                    // SCL高的时候SDA由高变低
                    ST_START_PULL:
                    begin
                        scl_low <= 1'b0;
                        sda_low <= 1'b1;

                        state <= ST_START_SCLLOW;
                    end

                    // 拉低SCL并准备地址bit7
                    ST_START_SCLLOW:
                    begin
                        scl_low <= 1'b1;

                        sda_low <= ~current_byte[7];

                        state <= ST_BIT_HIGH;
                    end

                    // SCL拉高
                    ST_BIT_HIGH:
                    begin
                        scl_low <= 1'b0;

                        state <= ST_BIT_END;
                    end

                    // 一个bit结束
                    ST_BIT_END:
                    begin
                        scl_low <= 1'b1;

                        if (bit_index > 0)
                        begin
                            bit_index <= bit_index - 1'b1;

                            sda_low <=
                                ~current_byte[
                                    bit_index - 1'b1
                                ];

                            state <= ST_BIT_HIGH;
                        end

                        else
                        begin
                            // 释放SDA等待从机ACK
                            sda_low <= 1'b0;

                            state <= ST_ACK_HIGH;
                        end
                    end

                    // ACK时钟高电平
                    ST_ACK_HIGH:
                    begin
                        scl_low <= 1'b0;

                        state <= ST_ACK_END;
                    end

                    // 检查ACK
                    ST_ACK_END:
                    begin
                        scl_low <= 1'b1;

                        if (sda_in)
                        begin
                            // NACK
                            ack_error <= 1'b1;

                            sda_low <= 1'b0;

                            state <= ST_STOP_PREP;
                        end

                        else if (
                            op_rw &&
                            (tx_stage == 0)
                        )
                        begin
                            // ==============================
                            // 读事务
                            // ==============================

                            if (op_read_count == 0)
                            begin
                                sda_low <= 1'b0;
                                state   <= ST_STOP_PREP;
                            end

                            else
                            begin
                                // 从地址ACK以后开始收数据
                                sda_low <= 1'b0;

                                bit_index <= 3'd7;
                                read_pos  <= 3'd0;
                                rx_shift  <= 8'd0;

                                state <= ST_READ_HIGH;
                            end
                        end

                        else
                        begin
                            // ==============================
                            // 写事务
                            // ==============================

                            if (tx_stage == 0)
                            begin
                                // 地址刚发送完成

                                if (op_write_count == 0)
                                begin
                                    sda_low <= 1'b0;

                                    state <= ST_STOP_PREP;
                                end

                                else
                                begin
                                    current_byte <= w0;

                                    bit_index <= 3'd7;
                                    tx_stage  <= 3'd1;

                                    sda_low <= ~w0[7];

                                    state <= ST_BIT_HIGH;
                                end
                            end

                            else if (
                                tx_stage <
                                op_write_count
                            )
                            begin
                                bit_index <= 3'd7;

                                case (tx_stage)

                                    3'd1:
                                    begin
                                        current_byte <= w1;
                                        sda_low <= ~w1[7];
                                    end

                                    3'd2:
                                    begin
                                        current_byte <= w2;
                                        sda_low <= ~w2[7];
                                    end

                                    default:
                                    begin
                                        current_byte <= w3;
                                        sda_low <= ~w3[7];
                                    end

                                endcase

                                tx_stage <=
                                    tx_stage + 1'b1;

                                state <= ST_BIT_HIGH;
                            end

                            else
                            begin
                                // 全部发送完成
                                sda_low <= 1'b0;

                                state <= ST_STOP_PREP;
                            end
                        end
                    end

                    // ==================================================
                    // READ DATA
                    // ==================================================

                    ST_READ_HIGH:
                    begin
                        // 主机释放SDA，从机驱动
                        sda_low <= 1'b0;

                        scl_low <= 1'b0;

                        state <= ST_READ_END;
                    end

                    ST_READ_END:
                    begin
                        scl_low <= 1'b1;

                        rx_shift[bit_index] <=
                            sda_in;

                        if (bit_index > 0)
                        begin
                            bit_index <=
                                bit_index - 1'b1;

                            state <= ST_READ_HIGH;
                        end

                        else
                        begin
                            // 保存完整字节

                            case (read_pos)

                                3'd0:
                                    rx_byte0 <= {
                                        rx_shift[7:1],
                                        sda_in
                                    };

                                3'd1:
                                    rx_byte1 <= {
                                        rx_shift[7:1],
                                        sda_in
                                    };

                                3'd2:
                                    rx_byte2 <= {
                                        rx_shift[7:1],
                                        sda_in
                                    };

                                3'd3:
                                    rx_byte3 <= {
                                        rx_shift[7:1],
                                        sda_in
                                    };

                                3'd4:
                                    rx_byte4 <= {
                                        rx_shift[7:1],
                                        sda_in
                                    };

                                default:
                                    rx_byte5 <= {
                                        rx_shift[7:1],
                                        sda_in
                                    };

                            endcase

                            // 最后一字节NACK
                            // 其余字节ACK
                            if (
                                read_pos + 1 >=
                                op_read_count
                            )
                                sda_low <= 1'b0;
                            else
                                sda_low <= 1'b1;

                            state <= ST_MACK_HIGH;
                        end
                    end

                    // 主机发送ACK/NACK
                    ST_MACK_HIGH:
                    begin
                        scl_low <= 1'b0;

                        state <= ST_MACK_END;
                    end

                    ST_MACK_END:
                    begin
                        scl_low <= 1'b1;

                        if (
                            read_pos + 1 >=
                            op_read_count
                        )
                        begin
                            sda_low <= 1'b0;

                            state <= ST_STOP_PREP;
                        end

                        else
                        begin
                            // 下一Byte
                            sda_low <= 1'b0;

                            read_pos <=
                                read_pos + 1'b1;

                            bit_index <= 3'd7;
                            rx_shift  <= 8'd0;

                            state <= ST_READ_HIGH;
                        end
                    end

                    // ==================================================
                    // STOP
                    // ==================================================

                    ST_STOP_PREP:
                    begin
                        // SCL低电平期间拉低SDA
                        scl_low <= 1'b1;
                        sda_low <= 1'b1;

                        state <= ST_STOP_SCLHIGH;
                    end

                    ST_STOP_SCLHIGH:
                    begin
                        // SDA保持低，先释放SCL
                        sda_low <= 1'b1;
                        scl_low <= 1'b0;

                        state <= ST_STOP_SDAHIGH;
                    end

                    ST_STOP_SDAHIGH:
                    begin
                        // SCL为高时释放SDA形成STOP
                        sda_low <= 1'b0;
                        scl_low <= 1'b0;

                        busy <= 1'b0;
                        done <= 1'b1;

                        state <= ST_IDLE;
                    end

                    default:
                    begin
                        busy  <= 1'b0;
                        state <= ST_IDLE;
                    end

                endcase
            end

            else
            begin
                div_cnt <= div_cnt + 1'b1;
            end
        end
    end
end

endmodule
