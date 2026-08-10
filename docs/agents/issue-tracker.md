# Issue tracker: Local Markdown

exit-forge 的工单与 spec 以 markdown 文件存放在 `.scratch/` 下（本项目无 git remote，Phase 1 使用本地追踪）。

## 约定

- 每个功能一个目录：`.scratch/<feature-slug>/`
- spec 放在 `.scratch/<feature-slug>/spec.md`
- 实现工单每个一张文件，位于 `.scratch/<feature-slug>/issues/<NN>-<slug>.md`，从 `01` 起编号——**绝不合并成单张 tickets 文件**
- 工单状态以 `Status:` 行记录在文件顶部
- 评论与讨论追加到文件底部 `## Comments` 标题下

## 技能说 "publish to the issue tracker" 时

在 `.scratch/<feature-slug>/` 下新建文件（必要时建目录）。

## 技能说 "fetch the relevant ticket" 时

读取对应路径的文件。用户通常会直接给出路径或工单号。

## Wayfinding 操作

- **Map**: `.scratch/<effort>/map.md`
- **子工单**: `.scratch/<effort>/issues/NN-<slug>.md`，含 `Type:` 与 `Status:` 行
- **阻塞**: `Blocked by: NN, NN` 行；被列出的工单全部 resolved 才算 unblocked
- **Frontier**: 扫描 `.scratch/<effort>/issues/` 找 open/unblocked/unclaimed 文件，按编号从小到大
