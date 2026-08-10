# Domain Docs

如何消费本仓库的领域文档。

## 探索前先读

- 根目录的 **`CONTEXT.md`**
- 需要动手的区域相关的 **`docs/adr/`** 里的 ADRs

若文件不存在则**静默继续**，不要标记缺失、不要主动建议现在就创建——`/domain-modeling`（经由 `/grill-with-docs`）会在术语或决定真正被敲定时懒创建它们。

## 目录结构（single-context，本项目采用）

```
/
├── CONTEXT.md
├── docs/adr/
│   └── 0001-...
└── (未来 src/ 等实现)
```

## 使用 glossary 的词汇

输出命名领域概念时（工单标题、重构提案、假设、测试名），用 `CONTEXT.md` 里定义的术语，不要漂移到它明确回避的同义词。

若需要的概念不在 glossary 里，是一个信号：要么你在发明项目不用的语言（重新考虑），要么真有缺口（由 `/domain-modeling` 记下）。

## 标注 ADR 冲突

若输出与既有 ADR 矛盾，显式指出，不要静默覆盖：

> _Contradicts ADR-0001 (...) — but worth reopening because…_
