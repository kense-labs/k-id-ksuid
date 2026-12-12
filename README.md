# k-id-ksuid

K0187 · 时间排序标识 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 [KSUID](https://github.com/segmentio/ksuid) 的 20 字节布局、时间纪元和 27 字符 Base62 编解码，逐字节进位检查 160 位溢出。生成使用 K 系统随机源，另提供指定载荷接口。未证明系统熵质量或并发唯一性。

## 使用与验证

在消费项目运行 `k add kense-labs/k-id-ksuid` 和 `k lock`，然后在源码中使用 `import id_ksuid;`。

[实现](id_ksuid.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

六个秒值、八种载荷，以任意精度整数按 62 的幂独立生成文本，另注入非法字符或超范围首位，检查字段、往返与输出保留。端到端覆盖公开样例、短载荷、系统熵和时刻边界。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
