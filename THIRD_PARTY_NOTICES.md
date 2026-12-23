# Third-Party Notices / 第三方组件归属

zExpression 根目录的 MIT 许可证适用于本项目作者编写整理的代码与文档。`src/` 中为保持独立可用而携带的部分 Z 系支撑单元包含或源自下列第三方工作，其原始版权与许可仍归各自权利人，不因根目录 MIT 声明而改变。

## 随仓库携带的第三方组件

- JsonDataObjects（`src/Z.Delphi.JsonDataObjects.pas`）：MIT，Copyright (c) 2015-2016 Andreas Hausladen。
- MD5 汇编（`src/Z.MD5.pas`、`src/Z.MD5_32.asm`、`src/Z.MD5_64.asm` 及目标文件）：Peter Sawatzki / Maxim Masiutin 的公开工作，MPL-2.0 或 LGPL-3.0-or-later 双许可。
- Blowfish（`src/Z.Cipher.imp_TBlowfish.inc`）：mbed TLS 实现移植，Apache-2.0，Copyright (c) ARM Limited。
- Serpent（`src/Z.Cipher.imp_TSerpent.inc`）：Serpent 官方参考实现移植；上游未附明确许可文本，列为需继续复核的残余风险。
- AES 与 Int128（`src/Z.AES.pas`、`src/Z.Int128.pas`）：文件保留 EldoS / Alexander Ionov 与 eStreamSoftware/delphi-int128 的历史来源注释，相关归属与许可状态需继续复核。
- Snappy（`src/Z.Snappy_Pas.pas`）：Google Snappy 算法的纯 Pascal 实现，算法参考实现为 BSD-3-Clause。
- LZ4（`src/Z.LZ4_Pas.pas`）：文件头声明 MIT，Copyright (c) 2026 by.LaoZhang qq600585。

## 使用与再分发提示

- 第三方组件的具体许可文本请在使用与再分发前核对；如无明确许可文本的组件，请自行评估或替换。
- 本仓库按“现状”提供，不附带任何专利或权利无瑕疵担保；本说明不构成法律意见。