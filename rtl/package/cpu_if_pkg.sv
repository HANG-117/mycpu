`ifndef CPU_IF_PKG_SV
`define CPU_IF_PKG_SV

package cpu_if_pkg;
    // IF 到 ID 的数据包裹：只放“重数据”
    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] instr;
        logic [31:0] pred_target;
    } if_id_data_t;
endpackage

`endif // CPU_IF_PKG_SV
