<div align="right">
  🌍 <a href="README.md"><b>English</b></a> &nbsp;|&nbsp; <b>Русский</b>
</div>

<div align="left">
  ⬅️ Назад к <a href="https://github.com/devops-arcgeom/devops-portfolio/blob/main/README.ru.md#track-a"><b>DevOps-портфолио</b></a> &nbsp;·&nbsp; <b>Тег:</b> cloud &nbsp;·&nbsp; <a href="https://github.com/devops-arcgeom/aws-eks-platform/blob/main/README.ru.md"><b>aws-eks-platform</b></a> &nbsp;·&nbsp; <a href="https://github.com/devops-arcgeom/cloudflare-zero-trust-edge/blob/main/README.ru.md"><b>cloudflare-zero-trust-edge</b></a>
</div>

<div align="center">

# Слоистый Terraform для AWS

### Изолированный state. Нативный S3-локинг. Ноль статичных ключей.

**Мультиокружающий Terraform-шаблон для AWS VPC, EKS, Karpenter и RDS.**

<br />

[![Terraform](https://img.shields.io/badge/PLAN-~70%25%20БЫСТРЕЕ-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](#overview)
[![AWS](https://img.shields.io/badge/AWS-5%20СЛОЁВ%20STATE-FF9900?style=for-the-badge&logo=amazonwebservices&logoColor=white)](#how-it-works)
[![Locking](https://img.shields.io/badge/DYNAMODB-0%20ТАБЛИЦ-10B981?style=for-the-badge)](#overview)
[![Auth](https://img.shields.io/badge/КЛЮЧИ-0%20(100%25%20OIDC)-2563EB?style=for-the-badge&logo=githubactions&logoColor=white)](#security)

<p>
  <a href="#overview">💎 <b>Обзор</b></a> &nbsp;·&nbsp;
  <a href="#features">✨ <b>Возможности</b></a> &nbsp;·&nbsp;
  <a href="#how-it-works">⚡ <b>Как работает</b></a> &nbsp;·&nbsp;
  <a href="#security">🛡️ <b>Безопасность</b></a> &nbsp;·&nbsp;
  <a href="#deploy">🚀 <b>Запуск</b></a> &nbsp;·&nbsp;
  <a href="#files">📚 <b>Файлы</b></a> &nbsp;·&nbsp;
  <a href="#faq">❓ <b>FAQ</b></a>
</p>

<p>
  <a href="#deploy"><img src="https://img.shields.io/badge/%F0%9F%9A%80%20БЫСТРЫЙ%20СТАРТ-0066FF?style=for-the-badge" alt="Быстрый старт" /></a>
  <a href=".github/workflows/terraform-drift.yml"><img src="https://img.shields.io/badge/КОНТРОЛЬ%20ДРИФТА%20CI-181717?style=for-the-badge&logo=githubactions&logoColor=white" alt="Контроль дрифта CI" /></a>
  <a href="https://github.com/devops-arcgeom/devops-portfolio/blob/main/README.ru.md#projects"><img src="https://img.shields.io/badge/%E2%AC%85%20ВСЕ%20РЕПО-10B981?style=for-the-badge" alt="Все репо" /></a>
</p>

</div>

---

<a id="overview"></a>
## 💎 Обзор и измеримый эффект

Переиспользуемые модули полностью отделены от конфигураций аккаунтов (dev 111111111111 и prod 333333333333), а инфраструктура внутри каждого окружения разбита на **5 независимых слоёв state** для быстрого и безопасного изменения.

| Задача | Было | **Стало (измеримый эффект)** |
| :--- | :--- | :--- |
| **Медленный plan** | Один монолитный state | **5 изолированных слоёв** — **~70% быстрее plan** и малый радиус поражения |
| **Блокировка state** | Отдельная таблица DynamoDB | **0 таблиц DynamoDB** — нативный S3-локинг (Terraform 1.10+) |
| **Доступ из CI** | Долгоживущие IAM-ключи | **0 статичных ключей** — 100% короткоживущие роли GitHub OIDC |
| **Скрытый дрифт** | Ручные правки в консоли незаметны | **Будний cron 03:00 UTC** с безопасными алертами в Slack/Telegram |

> ☁️ Тег: **cloud** — стыкуется напрямую с **[aws-eks-platform →](https://github.com/devops-arcgeom/aws-eks-platform/blob/main/README.ru.md)**.

---

<a id="features"></a>
## ✨ Ключевые возможности

<table>
<tr>
<td valign="top" width="50%">

### 🏗️ Модульная архитектура AWS
* **3-уровневый VPC** (public, private и изолированные подсети БД) с тегами для ALB и Karpenter
* **Современный EKS** с API access entries, выделенной On-Demand группой system и SQS/IAM для Karpenter
* **Приватный RDS PostgreSQL** с ротацией пароля в Secrets Manager и доступом строго от SG нод EKS

</td>
<td valign="top" width="50%">

### 🤖 Контроль и автоматизация
* **KMS-шифрование S3 state**, версионирование, TLS-only политика и защита от удаления
* **PR quality gate:** проверка формата, TFLint, Trivy (HIGH/CRITICAL), validate и матричный plan
* **Декларативный рефакторинг** через refactoring.tf (moved, import, removed) с ревью в PR

</td>
</tr>
</table>

---

<a id="how-it-works"></a>
## ⚡ Как это работает

1. **Один раз на аккаунт** — слой 00-bootstrap создаёт шифрованный S3-бакет и KMS-ключ.
2. **Применение снизу вверх** — Network → EKS → RDS → Kubernetes Addons.
3. **Проверка каждого PR** — линтинг, сканирование и read-only plan через OIDC.
4. **Ежедневный контроль дрифта** — будний запуск находит ручные правки без утечки вывода plan.

```mermaid
flowchart LR
    B["00-bootstrap\nS3 · KMS"] --> N["10-network\n3-Tier VPC"] --> E["20-eks\nEKS · System MNG"]
    N --> R["30-rds\nPrivate PG16"]
    E -->|node SG| R
    E -->|endpoint / OIDC| A["40-k8s-addons\nKarpenter · LBC · ESO"]
```

---

<a id="security"></a>
## 🛡️ Безопасность и надёжность

<table>
<tr>
<td valign="top" width="50%">

### 🔑 Только OIDC в CI/CD
В GitHub нет статичных AWS-ключей — workflow используют короткоживущие IAM-роли.

</td>
<td valign="top" width="50%">

### 🗄️ Изолированный слой БД
У RDS нет выхода в интернет, доступ открыт строго от Security Group воркер-нод EKS.

</td>
</tr>
<tr>
<td valign="top" width="50%">

### 🏷️ Безопасный Karpenter
Контроллер живёт на On-Demand нодах system; тег discovery висит только на node SG.

</td>
<td valign="top" width="50%">

### 🚫 Безопасные алерты
В чат уходит только статус, окружение, слой и ссылка — никогда сырой вывод plan.

</td>
</tr>
</table>

---

<a id="deploy"></a>
## 🚀 Быстрый старт

| Шаг | Слой | Действие |
| :-: | :--- | :--- |
| **0** | 00-bootstrap | Создать KMS-ключ и S3-бакет state (один раз на аккаунт) |
| **1–3** | 10-network · 20-eks · 30-rds | Развернуть VPC, EKS + Karpenter IAM/SQS и RDS |
| **4** | 40-k8s-addons | Установить Karpenter Helm, AWS LBC, ESO и Metrics Server |

<details>
<summary>📋 <b>Показать команды проверки и запуска</b></summary>

```console
terraform fmt -check -recursive .
terraform -chdir=environments/dev/00-bootstrap init
terraform -chdir=environments/dev/00-bootstrap apply
for layer in 10-network 20-eks 30-rds 40-k8s-addons; do
  terraform -chdir="environments/dev/${layer}" init
  terraform -chdir="environments/dev/${layer}" apply
done
```

</details>

---

<a id="files"></a>
## 🏗️ Стек и ключевые файлы

<div align="center">
  <img src="https://skillicons.dev/icons?i=aws,terraform,githubactions,kubernetes" alt="AWS, Terraform, GitHub Actions, Kubernetes" />
</div>

<br />

| Файл | Назначение |
| :--- | :--- |
| **[modules/network/main.tf](modules/network/main.tf)** | 3-уровневый VPC с переключением NAT (цена / HA) |
| **[modules/eks/main.tf](modules/eks/main.tf)** | EKS API mode, группа system и ресурсы Karpenter |
| **[modules/rds/main.tf](modules/rds/main.tf)** | Приватный RDS с шифрованием и Secrets Manager |
| **[modules/k8s-addons/main.tf](modules/k8s-addons/main.tf)** | Helm-релиз Karpenter и EKS Blueprints addons |
| **[.github/workflows/terraform-pr.yml](.github/workflows/terraform-pr.yml)** | PR-проверки (fmt, TFLint, Trivy, OIDC plan) |
| **[.github/workflows/terraform-drift.yml](.github/workflows/terraform-drift.yml)** | Контроль дрифта с безопасными алертами |

<details>
<summary>📂 <b>Показать дерево файлов</b></summary>

```text
terraform-aws-iac/
├── .github/workflows/  # terraform-pr.yml, terraform-drift.yml
├── modules/            # network, eks, rds, k8s-addons
├── environments/       # dev и prod (00-bootstrap .. 40-k8s-addons)
├── .gitignore
├── LICENSE
├── README.md
└── README.ru.md
```

</details>

---

<a id="faq"></a>
## ❓ Частые вопросы

<details>
<summary><b>Почему нет таблицы DynamoDB для блокировки state?</b></summary>

Начиная с Terraform 1.10 поддерживается нативный S3-локинг через условную запись, что убирает лишнюю таблицу и IAM-права.

</details>

<details>
<summary><b>Зачем выносить 40-k8s-addons отдельно от 20-eks?</b></summary>

Это исключает циклические ошибки plan, разделяет циклы обновлений и гарантирует чистый destroy сверху вниз до удаления VPC.

</details>

---

<div align="center">

<p>
  <a href="https://github.com/devops-arcgeom/devops-portfolio/blob/main/README.ru.md#track-a">🏠 <b>Назад к портфолио</b></a> &nbsp;·&nbsp;
  <a href="https://github.com/devops-arcgeom/aws-eks-platform/blob/main/README.ru.md"><b>aws-eks-platform</b></a> &nbsp;·&nbsp;
  <a href="https://github.com/devops-arcgeom/cloudflare-zero-trust-edge/blob/main/README.ru.md"><b>cloudflare-zero-trust-edge</b></a> &nbsp;·&nbsp;
  <a href="#deploy">запуск</a> &nbsp;·&nbsp;
  <a href="#security">безопасность</a> &nbsp;·&nbsp;
  <a href="#faq">faq</a>
</p>

<p><b>Часть <a href="https://github.com/devops-arcgeom/devops-portfolio/blob/main/README.ru.md">DevOps-портфолио</a> — Тег: cloud.</b></p>

<p><sub>#Terraform &nbsp;·&nbsp; #AWS &nbsp;·&nbsp; #EKS &nbsp;·&nbsp; #IaC &nbsp;·&nbsp; #OIDC &nbsp;·&nbsp; #DriftDetection</sub></p>

</div>
