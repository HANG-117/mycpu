package cpu_rob_pkg;

    // ROB 参数集中在本项目自己的 package 中。tag 由槽号和每槽独立代际号
    // 组成，防止 flush/recover 后的迟到完成结果写入已复用槽位。
    localparam int ROB_ENTRY_NUM   = 16;
    localparam int ROB_INDEX_WIDTH = $clog2(ROB_ENTRY_NUM);
    localparam int ROB_GENERATION_WIDTH = 8;
    localparam int ROB_TAG_WIDTH   = ROB_INDEX_WIDTH + ROB_GENERATION_WIDTH;
    localparam int ROB_COUNT_WIDTH = ROB_INDEX_WIDTH + 1;
    localparam int PHY_REG_NUM     = 48;
    localparam int PHY_REG_WIDTH   = $clog2(PHY_REG_NUM);

    typedef logic [ROB_TAG_WIDTH-1:0] rob_tag_t;
    typedef logic [PHY_REG_WIDTH-1:0] phy_reg_t;

    typedef struct packed {
        logic                       valid;
        logic [31:0]                pc;
        logic [31:0]                instr;
        logic                       rd_wen;
        logic [4:0]                 rd;
        logic [PHY_REG_WIDTH-1:0]   new_phy_rd;
        logic [PHY_REG_WIDTH-1:0]   old_phy_rd;
        logic                       is_branch;
        logic                       is_store;
        logic                       is_csr;
        logic                       is_mmio;
        logic                       is_mret;
    } rob_alloc_lane_t;

    typedef struct packed {
        rob_alloc_lane_t lane0;
        rob_alloc_lane_t lane1;
    } rob_alloc_bundle_t;

    typedef struct packed {
        logic         valid;
        rob_tag_t     tag;
        logic [31:0]  rd_wdata;
        logic         exception_valid;
        logic [31:0]  exception_cause;
        logic [31:0]  exception_tval;
        logic         branch_mispredict;
        logic [31:0]  recovery_pc;
        logic [31:0]  store_addr;
        logic [31:0]  store_wdata;
        logic [3:0]   store_be;
        logic         is_mmio;
        logic         csr_write;
        logic [11:0]  csr_addr;
        logic [31:0]  csr_wdata;
    } rob_complete_lane_t;

    typedef struct packed {
        rob_complete_lane_t lane0;
        rob_complete_lane_t lane1;
    } rob_complete_bundle_t;

    typedef struct packed {
        logic                       valid;
        rob_tag_t                   tag;
        logic [31:0]                pc;
        logic [31:0]                instr;
        logic                       rd_wen;
        logic [4:0]                 rd;
        logic [31:0]                rd_wdata;
        logic [PHY_REG_WIDTH-1:0]   new_phy_rd;
        logic [PHY_REG_WIDTH-1:0]   old_phy_rd;
        logic                       is_branch;
        logic                       is_store;
        logic                       is_csr;
        logic                       is_mmio;
        logic                       is_mret;
        logic                       exception_valid;
        logic [31:0]                exception_cause;
        logic [31:0]                exception_tval;
        logic                       branch_mispredict;
        logic [31:0]                recovery_pc;
        logic [31:0]                store_addr;
        logic [31:0]                store_wdata;
        logic [3:0]                 store_be;
        logic                       csr_write;
        logic [11:0]                csr_addr;
        logic [31:0]                csr_wdata;
    } rob_retire_lane_t;

    typedef struct packed {
        rob_retire_lane_t lane0;
        rob_retire_lane_t lane1;
    } rob_retire_bundle_t;

endpackage
