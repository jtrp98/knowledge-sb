---
owner: arch
status: active
---
# สารบัญสัญญาและข้อกำหนดการสร้าง App Shell (Contracts Index)

> แก้ล่าสุด: 2026-11-07 · สถานะ: **สัญญาระบบ Host, Authentication, Gateway & Updater**

เอกสารสัญญาการเชื่อมต่อและสเปกการสร้างของโมดูล App Shell:

| หมวดหมู่ | เอกสารสำคัญ | คำอธิบาย |
|---|---|---|
| **Host & Desktop Specs** | [des-001.md](./des-001.md), [des-001-host.md](./des-001-host.md), [des-004.md](./des-004.md) | สเปก Wails Desktop Host, Window Lifecycle, Process Management |
| **License & Entitlement** | [des-002.md](./des-002.md), [des-002-device-proof.md](./des-002-device-proof.md), [des-002-entitlement.md](./des-002-entitlement.md) | สัญญาการตรวจสอบ License, ผูกเครื่อง, ออฟไลน์ 3 วัน |
| **Auto Updater & Release** | [des-007.md](./des-007.md), [des-007-manifest.md](./des-007-manifest.md), [release-trust-001.md](./release-trust-001.md) | ระบบตรวจและอัปเดตแอปอัตโนมัติ, Hash Manifest และความปลอดภัย |
| **Gateway & gRPC** | [gateway-grpc-contract-001.md](./gateway-grpc-contract-001.md), [gateway-controller-entry-001.md](./gateway-controller-entry-001.md) | สัญญา gRPC Protobuf และ Controller Endpoint ระหว่าง Host กับ Gateway |
| **Authentication & Session** | [desktop-login-adapter-001.md](./desktop-login-adapter-001.md), [gateway-login-reuse-001.md](./gateway-login-reuse-001.md) | อะแดปเตอร์เข้าสู่ระบบ Cloud และ Guest Session |
| **OS Compatibility** | [os-compatibility-001.md](./os-compatibility-001.md), [windows10-compatibility-001.md](./windows10-compatibility-001.md) | สเปกความเข้ากันได้ Windows 10/11 และ macOS |
