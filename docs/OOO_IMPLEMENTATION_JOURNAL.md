# MyCPU 乱序单发射实施日志

本日志逐步记录从当前有限越序原型演进到完整乱序单发射后端的实施证据。路线图
写目标，本日志只写已经发生的操作和实际结果。每个绿色 checkpoint 都必须同时
满足对应阶段的定向测试与回归门禁；未执行的验证一律标为未验证。

## 记录格式

每个步骤固定记录：

- 目标和单一主要假设；
- 参考设计与本项目适配取舍；
- 修改文件；
- 执行命令和实际结果；
- 风险、失败实验和未执行验证；
- 本地 Git checkpoint 提交号。

## 外部参考与采用边界

- [RSD](https://github.com/rsd-devel/rsd)：主要结构参考。它同为 RV32、
  SystemVerilog、FPGA/Verilator 方向；参考其 RenameLogic、Scheduler、
  ActiveList 和 LoadStoreUnit 的职责划分，不复制其多发射规模和 RTL。
- [RIDECORE](https://github.com/ridecore/ridecore)：用于交叉检查传统 Verilog/FPGA
  乱序实现的模块边界；不直接移植代码。
- [BOOM](https://github.com/riscv-boom/riscv-boom)：用于核对 RAT/free-list/busy
  table、ROB 精确提交、issue queue 和 LSU 不变量；Chisel 实现不作为代码来源。

MyCPU 第一版固定为每拍最多单 rename、单 dispatch、单 issue。保留现有 16 项
ROB、双取指缓冲和按年龄退休接口，逐步加入 48 项 PRF、单宽重命名、紧凑 IQ、
完成仲裁和保守 LSQ。每一阶段先保持旧路径可比较，再切换活动数据通路。

## 2026-08-02：步骤 0——基线审计与工作分支

### 目标

在任何乱序 RTL 修改前，确认真实活动结构、封存已有 v2/MMIO 修正，并建立独立
工作分支和可复查记录。

### 审计结论

- 起始 HEAD：`33c5a0d0d80d75aa041017e2d8c7a59a10428db9`；起始分支：
  `双发射`；工作区原有 10 个未提交文件，均属于 v2/MMIO 硬约束修正。
- 当前后端不是完整乱序核。活动 RTL 为单 dispatch/单选择，含 16 项 ROB 和一个
  `cpu_blocked_issue_slot`；老 token 未就绪时至多允许一条年轻 ready 简单 ALU
  越过。尚无 RAT、RRAT、PRF、通用 IQ 或独立 LSQ。
- Git 留有 2026-07-27 的交互式 rebase 元数据，目标分支为`尝试提升ipc`，
  `orig-head=febbbbdd2a9cadf67552cec3c59c9e4f6656462c`，与当前 HEAD/分支不一致。
  使用 `git rebase --quit` 只清除遗留元数据；清理前后 HEAD 和 10 个工作区文件
  保持不变。没有使用可能重置历史的 `git rebase --abort`。
- 已建立本地分支 `ooo-single-issue`，不推送远端。

### 已执行验证

- `make test_sim_config`：PASS，输出
  `[PASS] simulation configuration and signature checks`；由于 MSYS2 `/tmp` 写权限，
  该测试经用户授权在沙箱外执行。
- Verilator 全核 `--lint-only -Wno-fatal -Wno-UNOPTFLAT`：PASS；保留既有
  `TIMESCALEMOD` 和 IROM/端口位宽告警。
- `git diff --check`（限定 10 个变更文件）：退出码 0；仅有本机 LF→CRLF 提示。
- 完整 `make -B sim`、Spike、full 和 v2：本步骤尚未重跑；此前审计确认当前
  MSYS2 缺少 `/usr/local/include/riscv/mmu.h`，必须在进入活动重命名接线前恢复
  Spike 构建门禁。

### 存档状态

- checkpoint 00 本地标签：`checkpoint-00-v2-baseline`。标签在本节和既有
  v2/MMIO 修改提交后建立；实际提交号以
  `git rev-parse checkpoint-00-v2-baseline` 为准。
- 本步骤不修改 CPU/SoC 数据通路，不声称任何 IPC 或 PPA 改善。

## 2026-08-02：步骤 1——既有 blocked-token 槽独立门禁

### 目标和边界

在扩展等待窗口前，证明现有一项槽不会被错误generation唤醒、不会丢失spill同拍
完成，并能在恢复时无条件清空。本步骤只新增验证，不改变活动CPU RTL。

### 修改

- 新增`tests/tb_blocked_issue_slot.sv`和`make test_blocked_issue`；
- manifest新增`blocked_issue` suite并加入smoke/full，统一runner和报告生命周期
  不变；
- 定向场景：reset、blocked spill、same-index/new-generation拒绝、matching wakeup、
  same-edge spill+wakeup、两个源分别唤醒、same-edge wakeup+consume、flush resident
  和flush覆盖新spill。

### 验证结果

- blocked issue：PASS；统一runner独立suite：1/1 PASS；
- ROB、DCache、MEM/DCache、pair decode：全部PASS；
- SimConfig、退休协议、寄存器堆、CSR退休计数、dual fetch：全部PASS；
- 全核lint和manifest JSON解析：PASS；`git diff --check`退出码0；
- 功能RTL未变，未执行性能A/B和PPA。

### Spike工具链恢复记录

- `make -B sim`失败于缺少`/usr/local/include/riscv/mmu.h`；本机无其他Spike安装；
- 依据Spike官方README安装MSYS2 UCRT64 Boost 1.90和DTC 1.7.2，克隆官方源码
  `3d8eb089bd289c59dcb506f197a172e02beb7b5b`；
- configure能找到DTC、Boost头和lib目录，但找不到Boost.Regex库而退出。当前
  MSYS2包确实没有`libboost_regex*`；未生成或安装Spike。失败的临时源码目录
  已删除，已安装的Boost/DTC构建依赖保留；
- full/performance/v2继续标为未验证。shadow模块可继续开发，但在接通活动rename
  之前必须恢复Spike门禁。

### 存档状态

- checkpoint 01本地标签：`checkpoint-01-blocked-issue-gate`；实际提交号以
  `git rev-parse checkpoint-01-blocked-issue-gate`为准。

## 2026-08-02：步骤 2A——shadow RAT/RRAT/free-list/PRF

### 目标和边界

先建立可独立证明的单宽重命名状态，再考虑接入活动流水。该步骤不例化到
`myCPU.sv`，不改变架构寄存器读写、dispatch、issue、retirement 或 SoC 接口，
因此不能声称活动重命名或完整乱序单发射已经实现。

### 修改

- `cpu_rob_pkg.sv`把物理寄存器规模统一为48项，tag宽度仍为6位；
- 新增`cpu_rename_state.sv`：32项RAT、32项RRAT、p32–p47初始空闲、单分配口、
  retirement释放old physical、同拍释放再分配和恢复到已提交映射；
- 新增`cpu_physical_regfile.sv`：48×32位PRF及ready位图；allocation清ready，
  writeback置ready并提供当拍旁路，恢复只保留已提交映射为live的语义；
- 新增`tb_rename_shadow.sv`、`make test_rename_shadow`和manifest suite，并加入
  smoke/full。ready位图的反值承担busy语义，没有另外声称一套活动busy table；
- 模块内加入x0固定、映射范围、RAT/RRAT唯一性、映射不得出现在free-list、
  recovery期间不得分配等断言。

### 临界验证和实际结果

- 第一轮`make test_rename_shadow`功能PASS，但Verilator报告tag比较位宽扩展和多个
  always块共享循环变量的`MULTIDRIVEN`告警；未建立checkpoint；
- 改为显式物理tag上限类型、局部循环变量和定宽free count后重跑：PASS，输出
  `[RENAME-SHADOW-TEST] PASS`，上述新告警全部消失；
- 定向覆盖reset映射、x0/无目的不分配、首次p32分配、PRF busy/写回旁路、WAW、
  提交不得覆盖年轻RAT、old physical释放、free-list耗尽反压、无目的继续通过、
  同拍提交释放再分配、回收tag上的旧写回不得压过新allocation和全量恢复；
- `make test_rob test_blocked_issue`：两者PASS；统一runner执行
  `blocked_issue,rename_shadow`：2/2 PASS；manifest JSON解析PASS；
- Verilator整核`-Wall --lint-only -Wno-fatal -Wno-UNOPTFLAT`：退出码0，仅保留
  既有timescale、unused、reset和IROM/端口类告警；`git diff --check`退出码0，
  只有本机LF→CRLF提示；
- 最近完整full仍是历史79/79。两个新增suite使当前manifest预期81项，但Spike
  simulator仍因Boost.Regex缺失无法构建，所以没有81/81、五项性能或v2结论。

### 存档状态和下一门禁

- checkpoint 02A本地标签：`checkpoint-02a-shadow-rename`；实际提交号以
  `git rev-parse checkpoint-02a-shadow-rename`为准；
- 在接通活动rename前，必须恢复Spike构建并重跑full、固定五项和官方v2；之后
  才允许让ROB实际携带new/old physical并把操作数读取迁移到PRF。

## 2026-08-03：步骤 2B——Spike/完整门禁恢复

### 目标和边界

解除活动rename之前唯一剩余的工具链硬阻塞，恢复可重复的Spike全量差分、固定
五项和官方v2。本步骤只调整本机构建、镜像转换及runner，不修改CPU/SoC RTL，
所以不能声称活动RAT/PRF、通用IQ或LSQ已经实现。

### 失败路径和临界判断

- 官方Spike源码固定在`3d8eb089bd289c59dcb506f197a172e02beb7b5b`。UCRT64
  直接构建先后暴露POSIX syscall/类型兼容问题，不作为最终链接ABI；
- MSYS2 Boost 1.90没有旧式Boost.Regex链接库。改用Spike官方可配置的
  `--with-boost=no --with-boost-regex=no`，避免继续绑定缺失库；
- Windows checkout把`spike_dasm/spike_dasm_option_parser.cc`符号链接保存成
  单行路径文本；临时源码树中改为`#include "../fesvr/option_parser.cc"`，保持官方
  目标文件语义，没有改动Spike执行模型；
- MSYS动态库命名无法满足Cygwin/MSYS `-l`查找后，将同一官方构建产出的
  `libriscv.a`、`libsoftfloat.a`和`libfdt.a`安装到`/usr/local/lib`。最终链接顺序
  固定为`-lriscv -ldisasm -lsoftfloat -lfesvr -lfdt`。

### 可重复构建和代码修改

- Spike configure使用`CPPFLAGS=-D__addr_t_defined`、`CXXFLAGS=-D_DEFAULT_SOURCE`、
  `--with-boost=no --with-boost-regex=no`，MSYS `/usr/bin/g++`完成构建和安装；
- `makefile`允许覆盖`OBJ_DIR`并把它传给Verilator `--Mdir`；新增
  `HOST_MSYS_POSIX=1`，关闭Verilator内建`--build`后显式用MSYS g++/ar构建模型。
  默认UCRT64路径不变；
- `tests/convert_all.py`固定UTF-8输出并增加最小ELF32 little-endian section提取
  后备；`regression/scripts/run_regression.py`和`sim/run_perf_suite.py`支持
  `MYCPU_SIM`与Windows `.exe`发现，回归runner还增加无git命令时的HEAD解析；
- 活动RTL保持checkpoint 02A状态：单dispatch、最多单select、16项ROB、一个
  blocked-token有限旁路槽；shadow RAT/PRF仍未由`myCPU`例化。

### 临界验证和实际结果

- `make prepare_tests`：17个C源和32个ELF全部就绪。graph IROM/DRAM分别用后备
  提取和官方RISC-V objcopy生成，长度与SHA-256完全一致；pipeline `.text`为
  540字节，后备二进制与官方objcopy逐字节一致，hex为135行，DRAM为空；
- `tests/import_rv32ui.py`构建/导入40项允许测试；`make -C csr_test all`构建11项
  RV32IM_Zicsr测试；
- 第一次full 81/81 PASS但报告checkpoint为UNKNOWN；修复无git命令的元数据后
  第二次仍81/81 PASS，当前报告归档`20260803_140857`并正确记录02A提交号；
- 固定性能5/5 PASS：pipeline 2278/1795、divtest 2101/1064、branch 6783/5642、
  linkedlist 6143/4569、sort 76970/65997；总计94275 cycles / 79067 commits /
  weighted IPC 0.838685，branch mispredict 1002；
- 官方v2 100k-cycle探针无mismatch；全量日志
  `regression/reports/dataset/run_core_diff_20260803_141419.log`在cycle 472694819、
  commit 380344552首次进入最终自旋，稳定16拍后以472694835 cycles、380344568
  commits、IPC 0.804630 PASS；
- 删除/移走旧simulator后按新make路径重新链接`Vstudent_top.exe`，再跑pipeline
  差分仍PASS（2278 cycles），证明结果不依赖旧二进制；
- 当前固定集commit总数比阶段0.9少139，v2则提交数相同且周期多2034。该差异
  被记录为新工具链基线风险，不做性能收益解释；本步骤没有运行Yosys/Vivado。

### 存档状态和下一门禁

- 计划标签：`checkpoint-02b-spike-gates`；实际提交号以
  `git rev-parse checkpoint-02b-spike-gates^{commit}`为准；
- 只有本节证据、临时文件清理和工作树核验完成后才创建标签；
- 下一步是让ROB、RAT/RRAT和PRF真正携带new/old physical tag，保持单dispatch、
  单issue与精确head retirement。任何活动接线失败都回到本checkpoint分析，不把
  未通过full/v2的中间状态标成绿色存档。

## 2026-08-03：步骤 3A——双退休与选择性 rename 恢复接口

### 接线前审计

- 活动流水每拍只dispatch/issue一条，但ROB可以同拍退休两条；原shadow rename
  只有一个commit口，直接接入会漏掉lane1的RRAT更新和old physical释放；
- 分支误预测只杀恢复tag之后的年轻项。若直接`RAT=RRAT`，会丢掉所有更老未退休
  writer；若free-list只保留最终RAT映射，又会释放被存活WAW覆盖但仍可能被更老
  consumer引用的中间physical；
- WB只有一个执行completion口，但必须在ROB通过exact-generation tag接受后才
  写PRF；否则迟到的被杀结果可能污染已回收physical。

### 修改

- `cpu_rob_pkg`增加统一`phy_reg_t`；
- `cpu_rename_state`改为年龄有序双commit口：lane0先更新、年轻lane1后更新；两条
  stale physical进入release mask，allocation可同拍复用并最终清除选中项；
- rename增加选择恢复输入：32位arch-valid、32×6位arch→physical映射和48位
  surviving-physical位图。恢复以更新后的RRAT为底，覆盖存活映射并保留全部存活
  physical，恢复拍`rename_ready=0`；terminal全量恢复仍具有最终优先级；
- ROB在accepted recovery拍从head到recovery tag按年龄扫描；同arch后遇到的年轻
  writer覆盖map，但每个writer的new physical都进入live位图；同时导出accepted
  lane0 completion对应的ROB new physical；
- `cpu_retire_ctrl`导出physical WB、两条退休new/old physical和恢复扫描；`myCPU`
  只连接到未消费观察线。本阶段不例化rename/PRF，不改变活动数据路。

### 临界验证和结果

- 首次命令因沙箱不能重写MSYS `/tmp`而失败，没有进入RTL；在明确授权的同一
  构建目录重跑后，`test_rename_shadow`和`test_rob`均PASS；
- rename定向新增：同拍x7 WAW双退休由lane1映射获胜、两条old physical释放；
  synthetic selective recovery保留被x8年轻映射隐藏的旧physical，并暂停rename；
- ROB定向新增：p32→p33的存活x5 WAW、存活x6→p34、被杀年轻x5→p35；恢复输出
  x5→p33/x6→p34，live={p32,p33,p34}且不含p35，并把accepted completion tag
  正确映射到p32；
- `test_retire_protocol test_rob test_rename_shadow`三项PASS；统一runner的
  `rob,rename_shadow`为2/2 PASS；全核`-Wall --lint-only`退出码0，没有新增宽度/
  part-select/index错误，只有既有告警；`git diff --check`退出码0；
- 活动RTL行为未切换，因此没有重跑full、固定五项或v2，也不把02B结果记录成
  本轮结果。

### 存档与下一门禁

- 计划标签：`checkpoint-03a-rename-recovery`；实际提交号以
  `git rev-list -n 1 checkpoint-03a-rename-recovery`为准；
- 03B将真正例化RAT/RRAT/free-list/PRF，ROB allocation填入new/old physical，
  PRF只接受ROB认可的completion，ID源值切到physical映射；保持单dispatch、当前
  blocked-slot和架构GPR退休镜像，随后执行模块、full、固定五项与v2硬门禁。

## 2026-08-03：步骤 3B——活动 RAT/PRF 最小切换

### 活动接线

- `myCPU`例化`cpu_rename_state`和`cpu_physical_regfile`。rename fire严格等于真实
  ID→EX/ROB dispatch fire；ID源值和ready来自RAT映射PRF；
- `cpu_retire_ctrl`把dispatch的new/old physical写入ROB，且只把ROB认可的WB
  completion转换成PRF写回；双退休、选择恢复和trap全量恢复接入rename；
- `id_stage`把PRF busy/ready作为权威，精确ROB producer identity仅保留给现有
  blocked-token的当拍唤醒；架构GPR继续只在accepted retirement写入；
- 增加集成断言：rename/ROB dispatch fire一致、目的分配非零且不等于live old
  mapping、非目的指令不分配、physical WB不写p0。

### 临界失败、诊断和修复

1. 首次pipeline在cycle 0触发`physical register zero changed`。原因是SoC两级
   `safe_cpu_rst`未在仿真第一边沿对新模块可见，assertion早于第一次真实reset；
   在rename/PRF增加`reset_seen_q`，仅延迟断言武装，不改变功能同步复位；
2. CSR runner先通过镜像准备，随后在`_prepare/simulator`尝试默认`make sim`而
   INFRA_ERROR。原因是runner虽然支持`MYCPU_SIM`执行路径，prepare收集仍无条件
   构建默认模拟器；修复为显式覆盖时只跳过`simulator`准备，各case仍检查文件；
3. 首次完整v2无错执行到280M cycles / 225167008 commits后，在2004秒被外层工具
   超时终止。该轮记录为基础设施超时，不算PASS；扩大为70分钟窗口后从头完整跑通。

### 实际验证

- Python runner语法检查PASS；rename、ROB、blocked-slot三组定向PASS；CSR 11/11；
- 完整SoC重新构建成功；53模块`-Wall --lint-only`退出码0，仅既有告警；
- full归档`regression/reports/history/20260803_165809`：相同78个实际测试全部PASS，
  加2个prepare共80条PASS；02B的额外第81条只是默认simulator构建；
- 固定五项5/5：94275 cycles / 79067 commits / weighted IPC 0.838685，与02B逐项
  完全一致；
- v2 100k探针无mismatch；最终有效全量日志
  `regression/reports/dataset/run_core_diff_20260803_173420.log`为472694835 cycles /
  380344568 commits / IPC 0.804630，cycle 472694819首次最终自旋，稳定16拍。

### 存档边界与下一步

- 计划标签：`checkpoint-03b-active-rename`；只有文档同步、diff检查、提交和标签
  核验完成后才视为绿色存档；
- 本阶段已是活动rename，但仍没有多项IQ或独立LSQ。下一步新增参数化深度4 IQ，
  将physical src/dst、ready、ROB年龄、flush和WB wakeup作为第一批独立定向门禁，
  保持每拍单选择/单发射；IQ未通过full/性能/v2前不进入LSQ。

## 2026-08-03：步骤 4A——深度4 IQ独立门禁

### 修改与边界

- token增加physical rs1/rs2/dst；新增紧凑深度4 IQ，支持单enqueue/单issue、
  accepted physical WB双源唤醒、同拍enqueue折叠唤醒、任意选择压紧、满队列交换；
- selection为受限oldest-ready：队头ready可发任意类，队头阻塞只允许年轻
  simple-ALU越过；flush清空全部队列；
- IQ未在`myCPU`例化，活动调度和03B完全相同。

### 临界验证

- 第一轮`test_issue_queue`功能PASS，但occupancy直接索引数组产生9条width告警；
  用显式COUNT/INDEX转换修复后再次PASS且无新增告警；
- 定向覆盖错误physical不唤醒、双源独立唤醒、WB+enqueue同拍、满队列同拍交换、
  oldest-ready、禁止年轻load越过、选择后年龄压紧和flush；
- 统一runner执行`issue_queue,blocked_issue,rename_shadow,rob`为4/4 PASS；53模块
  全核lint退出码0；整机重建后pipeline保持2278/1795/0.787972；
- 未执行full、固定五项或v2。计划标签：`checkpoint-04a-issue-queue-gate`；04B才
  替换活动`id_ex_reg/blocked slot`路径并触发完整门禁。

## 2026-08-04：步骤 4B——活动深度4 oldest-ready IQ

### 步骤与临界点

1. 移除活动`id_ex_reg/blocked slot`，dispatch直接enqueue深度4 IQ，保留空队列同拍
   direct issue。第一次定向因direct issue也递减队列count而触发full断言；用
   `selected_valid`区分真实队列项后PASS；
2. 首次整机pipeline功能PASS但为3636 cycles。确认只等ROB accepted-WB太晚后，增加
   EX2与MEM formatted-result fast wake，physical dst随EX2/EXMEM/MEMWB传播；pipeline回到2318；
3. 首轮五项中divtest在PC `0x800000a0`的x8失配。`+store_debug`和VCD显示store已正确写
   `0x8013ffbc`，load实际地址也应相同，但L0 probe按architectural x2从旧producer取到
   `0x8013ffec`。early D-cache所有流水匹配改成physical tag后divtest PASS；
4. `-Wall`暴露跨rename/IQ/ROB/MEM/store-ready的`UNOPTFLAT`。依次拆分allocation、
   issue offer/fire、ROB exact-source/load-order查询、pending-load/control-transfer仲裁和
   registered store-done；最终当前accepted physical WB仍可同拍唤醒，lint保持零环；
5. 深度4五项候选100085；深度8为100080，只改善5 cycles且单项有退化，回退深度4；
   最终加入集成fire断言后重建，五项100087；
6. v2准备脚本在受限MSYS中两次止于march探测，未进入RTL。核对已有`v2.elf`及新HEX后，
   用`make -o prepare_dataset`运行同一最终二进制；100k探针无mismatch。

### 当前门禁

- 构建：52 modules PASS；lint：183 legacy warnings、`UNOPTFLAT=0`、`errors=0`；
- 定向：rename、ROB、blocked-slot、IQ全部PASS；CSR 11/11；
- full：实际79/79 PASS，归档`regression/reports/history/20260804_135259`；
- 性能：5/5，100087 cycles / 79067 commits / 0.789983，比03B慢6.17%；
- v2：100k为77378 commits、无mismatch；全量492872745 cycles / 380344568 commits /
  IPC 0.771689，cycle 492872729首次进入最终自旋并稳定16拍，报告
  `regression/reports/dataset/run_core_diff_20260804_135528.summary.txt`。

### 存档边界

当前只能称为“活动物理重命名 + 多项受限整数乱序选择 + 顺序提交的单发射核”。独立LSQ、
load replay、通用内存乱序和PPA均未完成。完整v2和文档同步已完成；diff与提交核验通过后
建立`checkpoint-04b-active-issue-queue`标签。

## 2026-08-04：步骤 5A——独立深度8 LSQ门禁

### 实现

- 新增紧凑年龄队列，仅保存load/store token；分配和metadata update均按exact ROB generation
  tag；退休支持两tag同拍删除并压紧，full时可用退休容量接收一条新memory token；
- load查询遍历自身之前的store：未知地址/MMIO硬阻塞；非别名忽略；同word多store按年龄
  byte overlay，完整覆盖forward，部分覆盖等待未来cache-response merge/replay；
- sparse LSQ恢复使用ROB head index到recovery index的环形距离，而不是搜索通常不在LSQ中的
  branch tag；full/terminal flush清空。

### 失败与修复

1. 首次`test_lsq`功能PASS，但test count比较有width告警，状态组合块的`entry_distance/count_d`
   缺显式默认值触发latch告警；增加cast/default后清零；
2. 独立lint第一次漏`--timing`产生15条`NEEDTIMINGOPT`，属于命令错误；补参数重跑；
3. 清unused告警时一次机械patch误改`update_entry/query_load`形参，lint立即报未定义`addr`；
   在任何提交前修正并重跑功能。最终仅共享package unused参数1条；
4. 受限沙箱不能写`C:/msys64/tmp`，授权相同make目标后复跑；未把INFRA失败计为RTL失败。

### 证据与边界

- 最终LSQ定向PASS；独立lint `latch=0,width=0,UNOPTFLAT=0,errors=0`；
- smoke 13/13；full 80/80，归档`regression/reports/history/20260804_195242`；
- pipeline保持2318/1795/0.774374。LSQ未在`myCPU`例化，活动内存顺序仍由ROB旧路径承担；
  计划标签`checkpoint-05a-lsq-gate`。05B接线后必须重新执行完整Spike/v2门禁。

## 2026-08-04：步骤 5B——LSQ影子接入与逐拍比较

### 接线

- `cpu_retire_ctrl`导出当前ROB head tag和双退休memory tag；`myCPU`例化16项`cpu_lsq`，使其
  容量与ROB一致；
- memory dispatch以`rob_ready && rename_ready && lsq_ready`共同门控，同一个
  `rename_dispatch_fire`完成ROB/IQ/LSQ分配；early store completion同时更新ROB与LSQ；
- LSQ接收双退休删除、accepted branch recovery的head/recovery index以及trap flush；
- MEM load比较blocked/forward/data，head store比较ready/address/wdata/be/MMIO。ROB仍驱动活动
  控制，LSQ只作shadow；任何不一致立即断言停止。

### 临界验证、失败与判定

1. `git diff --check`先通过；53模块完整Verilator/Spike重建PASS，说明端口和组合依赖可展开；
2. pipeline差分PASS；五项5/5且逐项与04B相同，总计100087 cycles；CSR 11/11；
3. 第一次full得到80 PASS、2 FAIL。失败仅为`sim_config`和`retire_protocol`，解压日志均为
   主机g++不能在`/tmp`创建临时文件；其他Verilator、C、RV32UI、CSR全部PASS。授权MSYS `/tmp`
   后原命令重跑82/82，确认是INFRA而非RTL；
4. v2 100k探针为100000 cycles / 77378 commits / IPC 0.773780，无Spike mismatch和
   影子断言；
5. 两次全量启动异常均按INFRA保留：一次直接工具运行无错到cycle 140000000 / commit
   107760898后被对话/工具上下文中断，日志为`run_core_diff_20260804_211443.log`；一次
   后台命令参数错误，只执行了`export`而未进入RTL，不计作CPU运行；
6. 最终独立后台运行PASS：492872745 cycles / 380344568 commits / IPC 0.771689，cycle
   492872729首次进入最终自旋并稳定16拍；有效报告为
   `regression/reports/dataset/run_core_diff_20260804_213415.summary.txt`，exit code 0、stderr为空。

### 当前边界

状态维护已活动，查询权威尚未切换；因此当前仍是ROB内存顺序 + LSQ shadow，不宣称load/store
乱序或IPC收益。全量v2与八文档同步已完成；diff审计和提交通过后以
`checkpoint-05b-shadow-lsq`存档。

## 2026-08-04：步骤 5C——LSQ查询权威切换

### 接线

- MEM阶段load blocked/forward/data和head-store addr/wdata/be/MMIO已消费LSQ输出；ROB保留
  同样查询并作反向断言；
- `cpu_lsq`增加第二early-load只读查询，依据compact队列位置只观察更旧store；
  未知地址、MMIO或同word字节重叠时阻塞，并与ROB early结果逐拍比较；
- ROB仍负责顺序retirement并生成head-store tag，因此查询权威切换不改变精确提交边界。

### 已完成门禁

1. 扩展后`test_lsq` PASS；53模块完整Verilator/Spike重建PASS；
2. 全核lint为errors 0、183条legacy warnings、`UNOPTFLAT=0`；
3. pipeline为2318/1795/0.774374；固定五项5/5，合计100087/79067/0.789983；CSR 11/11；
4. 当前manifest full 80/80，归档`regression/reports/history/20260804_223920`；
5. v2 100k为100000/77378/0.773780，无mismatch或断言；全量最终PASS：
   492872745 cycles / 380344568 commits / IPC 0.771689，cycle 492872729首次最终自旋，
   报告`regression/reports/dataset/run_core_diff_20260804_224022.summary.txt`为`RESULT: PASSED`、
   exit code 0，Error Context和stderr均为空；
6. pipeline runner首次因`MYCPU_SIM`缺`.exe`报missing artifact，未进入RTL；改正后PASS，
   该次为INFRA配置失败。

### 当前边界

当前可称为“LSQ查询权威 + ROB精确提交/反向shadow”，但仍没有memory越过、
violation detect/replay或部分字节merge。全量v2和八文档最终数字已完成；
diff审计和提交通过后以`checkpoint-05c-active-lsq`存档。
