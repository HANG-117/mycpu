package cpu_if_pkg;
    // IF 到 ID 的数据包裹：只放“重数据”
    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        logic [31:0] pred_target;
        logic [1:0] local_pht_state;
        logic [1:0] global_pht_state;
        logic [1:0] chooser_state;
        logic [5:0] local_pht_idx;
        logic [5:0] global_pht_idx;
        logic [5:0] chooser_idx;
    } if_id_data_t;
endpackage
