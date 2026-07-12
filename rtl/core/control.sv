// 集中式 control 已移除。
//
// 流水线握手由各阶段本地生成：
//   MEM   : mem_stage.allowin_o
//   EX2   : ex2_stage.allowin_o
//   EX1   : ex1_stage.allowin_o
//   ID    : id_stage.allowin_o / issue_valid_o
// 前递选择位于 ex1_stage，RAW 检测位于 id_stage。
// 本文件保留为空，避免旧的构建脚本引用不存在的路径。
