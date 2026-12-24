# zExpression

> **Z 系开源项目导航**：本项目属于 Z 系开源生态。项目入口 [zpascal.net/capability/zexpression.html](https://zpascal.net/capability/zexpression.html) · 能力与下载总览 [zpascal.net](https://zpascal.net/) · 桌面工作台 [Z-Studio](https://zpascal.net/zstudio.html) · 开源主页 [GitHub @PassByYou888](https://github.com/PassByYou888) · 问题反馈 [Issues](https://github.com/PassByYou888/zExpression/issues)


> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md)

**一个基于 Object Pascal 的动态表达式与非线性流程引擎，内置词法/语法解析、OpCode 运行时、向量与矩阵求值、序列脚本以及异步回调池，支持 Lazarus/FPC 与 Delphi，MIT 许可证。**

## 这个仓库有什么用

- **动态表达式求值**：`EvaluateExpressionValue` 支持算术、括号、幂、`div` / `mod`、三角函数、`Power`、`Sqrt`、`Sqr`、`Clamp`、`IfThen`、字符串拼接、位运算等常用能力，表达式可在运行时解析并缓存。
- **自定义运行时**：派生 `TOpCustomRunTime`，用 `RegOpM` 注册宿主变量与领域函数，即可把业务状态绑定进表达式；变量更新后再次求值会得到新结果。
- **向量与矩阵**：`EvaluateExpressionVector` 用分号分隔多条表达式并返回向量；`EvaluateExpressionMatrix(W, H, Expr)` 把向量按行优先组织为矩阵。
- **非线性流程**：`TExpression_Sequence` 支持多行脚本、`Do_Begin` / `Do_End` 挂起与恢复，由宿主在主循环中调用 `Progress` 推进；`TOpCode_NonLinear_Pool` 与 `TThreadPost` 支持异步回调与线程结果回到主循环。
- **纯源码独立闭包**：`src/` 目录携带表达式内核及其所需 Z 系支撑单元，不依赖外部 DLL；可直接复制到自己的 Lazarus/FPC 或 Delphi 工程中集成。
- **低集成成本**：核心入口只有少数几个单元与函数，适合嵌入脚本扩展、参数化公式、规则引擎、自动化流程与带界面的调试工具。

### 适用场景

- 软件里需要让用户配置数学公式、校验规则或条件表达式。
- 用 Pascal 编写由主循环驱动的多阶段流程，需要可暂停、可恢复的脚本。
- 在后台线程中批量计算表达式，并把结果安全投递回主线程更新界面。
- 需要一个能同时被 Lazarus/FPC 与 Delphi 工程引用的轻量表达式运行时。

## 仓库结构与使用

- `src/`：表达式内核与所需 Z 系支撑单元闭包，含 `Z.Expression.pas`、`Z.Expression.Sequence.pas`、`Z.OpCode.pas`、`Z.Parsing.pas` 与 `Z.Core.pas` 等。
- `demos/`：8 个 Lazarus/FPC 演示与 1 个 Delphi 兼容演示，每个演示目录都带有 `pmmake.pms` 生成的 `.lpi` 或 `.dproj` 工程入口。
- `demos/common/`：控制台演示共用输出单元 `ExpressionDemo.Kit.pas`。
- `tests/`：FPC 自测程序 `zExpressionSelfTest.lpr`，覆盖基础求值、自定义运行时、向量矩阵、序列流程与异步回调池。
- `docs/screenshots/`：两个 Lazarus LCL 演示在 Windows 下的真实界面截图。
- `pmmake.pms`：Pascal Make 工程描述，统一管理全部 Lazarus/FPC 与 Delphi 工程文件。
- `llms.txt`：面向 AI/Agent 的纯文本仓库入口索引。
- `THIRD_PARTY_NOTICES.md`：随仓库携带的第三方组件归属与许可提示。

### 最小接入

```pascal
uses
  SysUtils, Variants, Z.Expression;

var
  V: Variant;
begin
  V := EvaluateExpressionValue('Sin(PI / 2) * 10 + Sqrt(144) + Max(3, 9, 4)');
  WriteLn(VarToStr(V));  // 31
end.
```

### 自定义运行时

```pascal
type
  TMyRuntime = class(TOpCustomRunTime)
  public
    constructor Create;
    function op_x(var OP_Param: TOpParam): Variant;
  end;

constructor TMyRuntime.Create;
begin
  inherited Create;
  RegOpM('x', op_x);
end;

function TMyRuntime.op_x(var OP_Param: TOpParam): Variant;
begin
  Result := 7;
end;

// EvaluateExpressionValue('x * 2', RT)
```

### 重新生成工程并构建

```bash
pmmake pmmake.pms
pmmake pmmake.pms --build --mode=Release
```

也可以直接用 Lazarus 工具链构建单个工程，例如：

```bash
lazbuild demos/_04_ExpressionInspector/ExpressionInspector.lpi
```

### 运行自测与演示

```bash
bin/zExpressionSelfTest.exe
bin/_01_BasicEvaluator.exe
bin/_05_SequenceAutomation.exe
bin/ExpressionInspector.exe --ui-smoke
bin/NonLinearFlowStudio.exe --auto-run
bin/delphi/_90_DelphiCompatibility.exe
```

### 内部结构

```mermaid
flowchart LR
  Src["表达式脚本"] --> Parse["Z.Parsing 词法与语法"]
  Parse --> Op["Z.OpCode 操作码"]
  Op --> Expr["Z.Expression 求值器"]
  Expr --> Value["Variant 结果 / 向量 / 矩阵"]
  RT["TOpCustomRunTime 自定义宿主"] --> Expr
  Seq["Z.Expression.Sequence 序列流程"] --> MainLoop["宿主主循环 Progress"]
  Pool["TOpCode_NonLinear_Pool 异步池"] --> Callback["主循环回调"]
```

## 演示与功能入口

- `demos/_01_BasicEvaluator`：控制台演示基础算术、括号、幂、`div` / `mod`、三角/幂/夹取/条件函数与字符串拼接。
- `demos/_02_CustomRuntime`：控制台演示派生 `TOpCustomRunTime`、注册宿主变量与领域函数、变量更新后缓存表达式重算。
- `demos/_03_VectorMatrix`：控制台演示 `EvaluateExpressionVector` 与 `EvaluateExpressionMatrix`，输出 8 个向量结果与 4×4 矩阵。
- `demos/_04_ExpressionInspector`：Lazarus LCL 界面，窗体由 `ExpressionInspectorMain.lfm` 设计器文件与 `.pas` 成对承载（可在 Lazarus Form Designer 直接打开修改），左侧样例表达式列表，右侧表达式编辑、求值结果与内置函数目录，支持 `--ui-smoke` 自检退出。
- `demos/_05_SequenceAutomation`：控制台演示多行序列脚本、`Stage` / `Delay` / `Done` 自定义处理器、`Do_Begin` 挂起与主循环 `Post_Progress` 恢复。
- `demos/_06_NonLinearFlowStudio`：Lazarus LCL 界面，窗体由 `NonLinearFlowStudioMain.lfm` 设计器文件与 `.pas` 成对承载（可在 Lazarus Form Designer 直接打开修改），展示序列脚本编辑、运行日志与进度条，由主循环定时器推进 `Progress`，支持 `--auto-run` 与 `--ui-smoke`。
- `demos/_07_AsyncCallbackPool`：控制台演示 `TOpCode_NonLinear_Pool.Post_Execute_M`、表达式内 `Yield` 挂起、主循环调度恢复与完成回调校验。
- `demos/_08_ThreadedWorkers`：控制台演示 6 个后台线程并发求值，通过 `TThreadPost` 把结果投递回主循环回调并逐项校验。
- `demos/delphi/_90_DelphiCompatibility`：Delphi 兼容演示，验证基础求值、自定义运行时、向量求值与序列主循环恢复。

## 项目依赖关系

- **运行期依赖**：仅依赖 Object Pascal RTL 与 `src/` 内随仓库携带的单元闭包，不需要外部服务、数据库或动态库。
- **源码来源**：`src/` 取自 Z 系当前 `Z.Expression` / `Z.Expression.Sequence` / `Z.OpCode` 表达式体系及所需支撑闭包；不包含旧版 `lib/`、`samples/`、`tools/` 历史内容。
- **工具链**：以 Lazarus + FPC 为主，工程文件由 Pascal Make 统一生成；Delphi 工程仅保留一个轻量兼容性验证演示。
- **界面设计**：两个 LCL 演示全部采用 `.lfm` 文本设计器窗体 + `.pas` 成对结构，控件、锚定布局与事件绑定都保存在 `.lfm` 中；`.pas` 只处理行为与数据，不在代码中创建控件或写死坐标，可直接在 Lazarus Form Designer 接手修改。
- **第三方归属**：详见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。

## 代码与验证统计

- `src/` 共 86 个文件，其中 34 个 `.pas` 单元，另有 `.inc`、MD5 汇编与目标文件闭包。
- 演示工程共 9 个：8 个 Lazarus/FPC 演示 + 1 个 Delphi 兼容演示。
- FPC 自测共 39 项断言，全部通过（`passed=39 failed=0`）。
- Pascal Make Release 构建 10 个工程（9 个 Lazarus/FPC + 1 个 Delphi），全部通过（`builds=10 buildfailed=0`）。
- 已在 Windows x64 上实测 FPC 3.2.2 与 Delphi 37 编译运行；Linux 与 macOS 本轮未实测，需自行验证。

## 项目状态与边界

- **已实测**：Windows x64 下全部演示与控制台程序编译通过；控制台演示 01、02、03、05、07、08 与自测运行结果符合预期；LCL 演示 04、06 的 `.lfm` 设计器窗体可启动、完成真实求值/流程运行，并验证了缩小窗口后的锚定布局；Delphi 兼容演示编译并运行输出 `OK`。
- **表达式能力边界**：这是表达式与 OpCode 运行时，不是完整的 Pascal 编译器；支持数学、字符串、条件、位运算与宿主注册函数，但不等同于任意 Object Pascal 语句。
- **流程边界**：`TExpression_Sequence` 的暂停恢复由宿主主循环驱动，仓库提供主循环 `Progress`、回调池与线程投递示例，不内置特定 GUI 框架或调度器。
- **平台边界**：Linux 与 macOS 未在本轮重建中验证；`src/` 与工程文件保持跨平台 Pascal 写法，但采用前请自行在目标平台编译验证。
- **维护状态**：2026 年 12 月按现代 Z 系结构重建并持续维护。

## Demo 截图

### zExpression Inspector（Windows / Lazarus LCL）

动态表达式编辑、求值结果与内置函数目录，默认样例求值结果为 31。

![zExpression Inspector](docs/screenshots/zExpression_Inspector_windows.png)

### zExpression Non-Linear Flow Studio（Windows / Lazarus LCL）

多阶段流程脚本由主循环 `Progress` 推进，日志展示 `Do_Begin` 暂停与回调恢复，最终到达 `workflow-ready`。

![zExpression Non-Linear Flow Studio](docs/screenshots/zExpression_NonLinearFlowStudio_windows.png)

## 许可证

本项目采用 MIT License，详见 [`LICENSE`](LICENSE)。再分发时请保留版权声明与许可声明；第三方组件归属见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。

## 授权与法律风险自评清单

> 本清单为工程自评，不构成法律意见，也不构成权利无瑕疵担保；使用或分发前请阅读根 `LICENSE`、`THIRD_PARTY_NOTICES.md` 与 `LICENSES/`。

- **根许可**：MIT（见根目录 `LICENSE`）；第三方组件（如有）保留其原许可。
- **源码再分发**：保留根 `LICENSE`、版权声明、源文件头归属与第三方许可提示；修改第三方文件须保留原声明并注明修改。
- **二进制与模型分发**：随包附带本仓库的许可与第三方声明；若 Release 附件包含第三方库/模型，按上游要求附带其许可全文与归属。
- **商业/闭源分发**：可保留版权与许可声明后使用原创部分；如包含 GPL/LGPL/专有第三方文件，须先逐项核对其义务并替换或取得授权。
- **专利与标准**：如涉及编解码、算法、模型或行业标准，仓库许可不授予专利许可，商业分发前自行做 FTO/专利评估。
- **无担保**：软件按“现状”提供，不附带适销性、特定用途适用性或不侵权担保，使用风险自担。
- **结论**：如不能接受上述任一残余风险，请先替换相关组件、取得授权或停止使用/分发。

## 关于作者

作者：老张（QQ：600585）。初衷是让 Pascal 项目能以轻量方式获得现代表达式与非线性流程能力，并在 Lazarus/FPC 与 Delphi 之间保持可用。欢迎 Issue 与 PR；采用前请自行在目标平台编译验证。起始于 2026 年 12 月，重建维护中。
