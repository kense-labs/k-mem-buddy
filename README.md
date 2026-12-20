# k-mem-buddy

K1008 · 伙伴分配器 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

二叉树伙伴分配器，按阶分裂 2^k 块并在释放时与相邻伙伴合并，拒绝重复归还。

## 架构与安装

根门面 [`mem_buddy.k`](mem_buddy.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import mem_buddy;`：

```sh
k add kense-labs/k-mem-buddy --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](mem_buddy.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：请求字节 0..65 与多轮分配/合并序列共 48 组伙伴分裂与回收用例。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
