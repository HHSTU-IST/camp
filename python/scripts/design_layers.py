"""四层最小实现：接口声明在 domain，实现落在 infra。

运行：python design_layers.py
换存储只需另写一个 OrderRepo 实现，service 与 domain 一行都不改。
"""

from typing import Protocol


class RuleViolation(Exception):
    """业务规则不满足。由 api 翻译成 4xx，不在这里拼错误码。"""


class Order:
    """domain：规则与状态迁移。无 IO、无 import 任何外部层。"""

    def __init__(self, oid: str, paid: int) -> None:
        self.oid = oid
        self.paid = paid  # 单位：分
        self.refunded = 0

    def refund(self, cents: int) -> None:
        if cents <= 0:
            raise RuleViolation("退款金额必须为正")
        if self.refunded + cents > self.paid:
            raise RuleViolation("退款总额不能超过支付金额")
        self.refunded += cents


class OrderRepo(Protocol):
    """domain：接口。由 infra 实现，service 只依赖这个声明。"""

    def get(self, oid: str) -> Order: ...

    def save(self, order: Order) -> None: ...


class MemoryRepo:
    """infra：实现。换成 SqliteRepo / HttpRepo，上层不用动。"""

    def __init__(self) -> None:
        self._rows: dict[str, Order] = {}

    def get(self, oid: str) -> Order:
        return self._rows[oid]

    def save(self, order: Order) -> None:
        self._rows[order.oid] = order


def refund_order(repo: OrderRepo, oid: str, cents: int) -> int:
    """service：编排。取、判、存，规则本身不在这里。"""
    order = repo.get(oid)
    order.refund(cents)
    repo.save(order)
    return order.refunded


def handle_refund(payload: dict, repo: OrderRepo) -> dict:
    """api：翻译。请求体进，响应体出，不做业务判断。"""
    try:
        total = refund_order(repo, payload["oid"], payload["cents"])
    except RuleViolation as exc:
        return {"code": 409, "msg": str(exc)}
    return {"code": 0, "refunded": total}


if __name__ == "__main__":
    repo = MemoryRepo()
    repo.save(Order("A1", 10_000))
    print(handle_refund({"oid": "A1", "cents": 3_000}, repo))  # 通过
    print(handle_refund({"oid": "A1", "cents": 9_000}, repo))  # 超限
