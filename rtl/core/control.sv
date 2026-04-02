module control(
    //
    input  [4:0] IF_ID_rs1, IF_ID_rs2,       
    input  [4:0] ID_EX_rs1, ID_EX_rs2,       
    input  [4:0] ID_EX_rd,                   
    input  [4:0] EX_MEM_rd,                  
    input  [4:0] MEM_WB_rd,                  

    //
    input  ID_EX_MemRead,                   
    input  EX_MEM_RegWrite,                 
    input  MEM_WB_RegWrite,                 
    input  Branch_Taken,                    

    input lsu_stall,

    //
    output reg [1:0] ForwardA, ForwardB,     

    output reg PC_hold,
    output reg IF_ID_hold,                       
    output reg ID_EX_hold,
    output reg EX_MEM_hold,                  
                  
    output reg ID_EX_flush,                  
    output reg IF_ID_flush, 
    output reg MEM_WB_flush

);

    // ==========================================
    // 1. 数据前递逻辑 (Forwarding Unit)
    // ==========================================
    always @(*) begin
        // 默认不前推
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        // --- Forward A (rs1) ---
        //EX/MEM
        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs1)) begin
            ForwardA = 2'b10;
        end
        //MEM/WB
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs1)) begin
            ForwardA = 2'b01;
        end

        // --- Forward B (rs2) ---
        if (EX_MEM_RegWrite && (EX_MEM_rd != 5'b0) && (EX_MEM_rd == ID_EX_rs2)) begin
            ForwardB = 2'b10;
        end
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 5'b0) && (MEM_WB_rd == ID_EX_rs2)) begin
            ForwardB = 2'b01;
        end
    end

    // ==========================================
    // 2. 停顿与冲刷逻辑 (Hazard Detection Unit)
    // ==========================================
    always @(*) begin
        PC_hold     = 1'b0;
        IF_ID_hold  = 1'b0;
        ID_EX_hold  = 1'b0;
        EX_MEM_hold = 1'b0;
        IF_ID_flush = 1'b0;
        ID_EX_flush = 1'b0;
        MEM_WB_flush = 1'b0;
//结构冒险
        if (lsu_stall) begin
            PC_hold      = 1'b1; 
            IF_ID_hold   = 1'b1; 
            ID_EX_hold   = 1'b1; 
            EX_MEM_hold  = 1'b1; 
            MEM_WB_flush = 1'b1; 
        end
//控制冒险
        else if (Branch_Taken) begin
            IF_ID_flush = 1'b1;     
            ID_EX_flush = 1'b1;     
            PC_hold     = 1'b0;
            IF_ID_hold  = 1'b0;
        end
//数据冒险
        else if (ID_EX_MemRead && (ID_EX_rd != 5'b0) && 
           ((ID_EX_rd == IF_ID_rs1) || (ID_EX_rd == IF_ID_rs2))) begin
            PC_hold     = 1'b1;     
            IF_ID_hold  = 1'b1;     
            ID_EX_flush = 1'b1;     
        end
    end

endmodule