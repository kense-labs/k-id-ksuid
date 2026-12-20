# k-id-ksuid

K0187 · 时间排序标识 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 [KSUID](https://github.com/segmentio/ksuid) 的 20 字节布局、时间纪元和 27 字符 Base62 编解码，逐字节进位检查 160 位溢出。生成使用 K 系统随机源，另提供指定载荷接口。未证明系统熵质量或并发唯一性。

## 架构与安装

公开接口与实现位于 [`id_ksuid.k`](id_ksuid.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import id_ksuid;`：

```sh
k add kense-labs/k-id-ksuid --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](id_ksuid.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：六个秒值、八种载荷，以任意精度整数按 62 的幂独立生成文本，另注入非法字符或超范围首位，检查字段、往返与输出保留。端到端覆盖公开样例、短载荷、系统熵和时刻边界。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
