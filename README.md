# k-integration-stripe

K0598 · 支付事件适配 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Stripe 支付回调事件解码与验签：校验 evt_ 事件 ID、防重放 300s 时间窗口、签名一致性及重复事件幂等标记。

## 架构与安装

根门面 [`integration_stripe.k`](integration_stripe.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import integration_stripe;`：

```sh
k add kense-labs/k-integration-stripe --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](integration_stripe.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：事件 ID 前缀、时间戳偏移窗口、签名匹配与重复事件标志组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
