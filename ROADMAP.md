# Roadmap de implementação

Ordem sugerida para entregar o MVP alinhado ao bootstrap em [.agents/rails-project-bootstrap/SKILL.md](.agents/rails-project-bootstrap/SKILL.md) e ao plano de produto. Cada fase deve terminar com app subindo, migrações aplicáveis e checagens de autorização onde couber.

---

## Fase 0 — Pré-requisitos

- [x] Ler [.agents/GLOBAL.md](.agents/GLOBAL.md) e a skill de bootstrap.
- [x] Confirmar nome do app Rails e módulo (ex.: `CathResumeGen`).

---

## Fase 1 — Stack base (ordem fixa)

Concluir **antes** das funcionalidades de produto específicas do currículo.

| # | Entrega | Skills / notas |
|---|---------|----------------|
| 1.1 | [x] Rails + Docker Compose + PostgreSQL + `database.yml` via env + `.env.example` | `rails-docker-postgres` |
| 1.2 | [x] Devise + `User` + enum `role` (`guest`/`admin`) + seeds do admin + views de login (Tailwind) | `rails-devise-roles`, `rails-hotwire-tailwind-ui` (referência de login) |
| 1.3 | [x] Pundit + `ApplicationPolicy` + policies base (`UserPolicy`, `DashboardPolicy`) | `rails-pundit-authorization` |
| 1.4 | [x] Tailwind + Hotwire integrados; layout de autenticação | `rails-hotwire-tailwind-ui` |
| 1.5 | [x] Layout dashboard (sidebar, welcome, partials) + `DashboardController#show` | `rails-dashboard-shell` |
| 1.6 | [x] `Admin::UsersController` + CRUD de usuários + link na sidebar | `rails-admin-users-crud` |

**Checkpoint**: Login como admin e como guest; guest não acessa admin (403).

---

## Fase 2 — Convenções de código

| # | Entrega | Skills / notas |
|---|---------|----------------|
| 2.1 | [x] RuboCop/guia Rails, I18n base, rotas RESTful | `rails-style-guide-project` |
| 2.2 | [x] Padrão de service objects para lógica multi-etapa | `rails-service-objects` |

**Checkpoint**: Novos arquivos seguem o padrão acordado.

---

## Fase 3 — Layouts (admin)

| # | Entrega |
|---|---------|
| 3.1 | [x] Migration `resume_layouts` (`name`, `description`, `schema` jsonb, `active`) |
| 3.2 | [x] Model `ResumeLayout` + validação estrutural do `schema` |
| 3.3 | [x] `Admin::ResumeLayoutsController` + views CRUD + `ResumeLayoutPolicy` (só admin) |
| 3.4 | [x] Link “Layouts” na sidebar admin |

**Checkpoint**: Admin cria/edita layout com `schema` válido; layout inativo não aparece para escolha do profissional (quando Fase 4 existir).

---

## Fase 4 — Currículo do profissional

| # | Entrega |
|---|---------|
| 4.1 | [x] Migration `resumes` (`user_id` unique, `resume_layout_id`, `slug` unique, `published`, `field_values` jsonb, `field_visibility` jsonb) |
| 4.2 | [x] Model `Resume` + associações + validações mínimas (`slug`) |
| 4.3 | [x] Service: validar/salvar `field_values` e `field_visibility` contra o `schema` (BR-1, BR-2) |
| 4.4 | [x] `ResumesController` (área logada): edit/update/show; uma instância por usuário (lazy create) |
| 4.5 | [x] Views: formulário dinâmico + toggles de visibilidade por campo |

**Checkpoint**: Profissional preenche dados, controla visibilidade, define slug e publicado; apenas um `Resume` por usuário.

---

## Fase 5 — Público + métricas + PDF

| # | Entrega |
|---|---------|
| 5.1 | [x] Migration `resume_views` + model `ResumeView` |
| 5.2 | [x] `Public::ResumesController#show` HTML; policy pública vs preview dono/admin; registrar `ResumeView` (regra: só HTML ou HTML+PDF — documentar) |
| 5.3 | [x] Partial/presenter único para conteúdo da vitrine (BR-2) |
| 5.4 | [x] PDF: action + service + gem; paridade BR-3; ajuste Docker se precisar de Chromium |
| 5.5 | [x] `Admin::MetricsController#index` + policy + métricas (usuários, visualizações, opcional 30 dias) |
| 5.6 | [x] Link “Métricas” na sidebar admin |

**Checkpoint**: URL pública lista só campos visíveis; PDF igual à vitrine; admin vê números agregados.

---

## Fase 6 — Verificação final do MVP

- [x] Testes manuais ou automatizados cobrindo BR-1, BR-2, BR-3 e FRs críticos.
- [x] Revisão de I18n das telas principais.
- [x] Documentar decisão: **PDF download conta como `ResumeView`?** → **Não** (apenas carga HTML pública conta; ver [README.md](README.md) em “Público (visitante)” e nota em métricas admin).

**Nota:** Testes automatizados em `test/` (fixtures `resumes`, `resume_layouts`; model, integração, policy). Locale `pt-BR` cobre painel, erros 403, admin usuários, ações comuns e telas já traduzidas.

---

## Pós-MVP (backlog opcional)

- Atribuição de layout pelo admin (sem escolha do profissional).
- Versionamento de `schema` ou snapshots de layout.
- PDF assíncrono (job + notificação) se tempo de geração for problema.
- API REST / mobile — avaliar `rails-architecture-blueprint`.

---

## Referências

- [README.md](README.md) — objetivo, funcionalidades e requisitos.
- [ARQUITETURA.md](ARQUITETURA.md) — decisões arquiteturais.

OBS.: Importante! Não crie nada além do que está no roadmap.
OBS.: IMPORTANTE! Não crie nada além das skills listadas no roadmap.
OBS.: IMPORTANTE! A cada interação, marque com concluído o item que foi concluído "[x]"
OBS.: IMPORTANTE! Para cada interação, pare e leia o roadmap novamente e valide se existe algo a ser acrescentado.
OBS.: IMPORTANTE! Se você não souber o que fazer, leia o roadmap novamente e valide se existe algo a ser acrescentado. Ou pergunte ao usuário.
