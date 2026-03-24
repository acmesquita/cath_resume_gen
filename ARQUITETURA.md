# Arquitetura

Este documento registra **decisões arquiteturais** do projeto **cath_resume_gen**, alinhadas ao plano de produto e às skills em `.agents/`.

---

## 1. Stack e ambiente

| Decisão | Escolha | Motivo |
|--------|---------|--------|
| Framework | **Ruby on Rails** (versão estável atual no bootstrap) | Skill `rails-docker-postgres` e ecossistema das demais skills. |
| Banco de dados | **PostgreSQL** | JSONB para `schema`, `field_values` e `field_visibility`; recursos maduros para índices e consultas de métricas. |
| Desenvolvimento | **Docker Compose** (app + `postgres`) | Paridade de ambiente, `database.yml` via env/`DATABASE_URL`, volume nomeado para dados. |
| Frontend | **Hotwire (Turbo)** + **Tailwind CSS** | Skills `rails-hotwire-tailwind-ui` e `rails-dashboard-shell`; UI server-rendered com interações leves. |

---

## 2. Autenticação e autorização

| Decisão | Escolha | Motivo |
|--------|---------|--------|
| Autenticação | **Devise** no modelo `User` | Skill `rails-devise-roles`; fluxos de sessão e senha consolidados. |
| Papéis | Enum **`guest` (profissional)** e **`admin`** | Evita novo tipo “professional” no banco; aderência às skills de admin CRUD. |
| Registro público | Apenas criação de `guest`; `role` **nunca** permitido via params | Previne escalação de privilégio. |
| Autorização | **Pundit** (policies por recurso + `authorize` nos controllers) | Regra explícita no GLOBAL: não confiar só em UI oculta. |
| Admin | Namespace `Admin::` para superfícies de back-office | Separação clara de rotas e políticas (`UserPolicy`, `ResumeLayoutPolicy`, métricas). |

---

## 3. Modelo de domínio (dados)

### 3.1 Visão geral

- **`User`**: Devise + `role`; `has_one :resume` (MVP: um currículo por profissional).
- **`ResumeLayout`**: template criado pelo admin; `schema` (JSONB) define seções e campos (chave, label, tipo, obrigatoriedade).
- **`Resume`**: pertence a `User` e `ResumeLayout`; `slug` único; `published`; `field_values` (JSONB); **`field_visibility` (JSONB)** para BR-2; índice único em `user_id`.
- **`ResumeView`**: evento de visualização (append-only) ligado a `Resume` para métricas; opcionalmente IP/user-agent.

### 3.2 Schema dinâmico vs. colunas fixas

**Decisão**: Conteúdo do currículo em **JSONB** (`field_values`), guiado pelo **`schema`** do layout, em vez de colunas por campo de negócio.

- **Prós**: Novos campos no layout sem migração de colunas; admin evolui o template centralmente.
- **Contras**: Validação e formulários são **gerados**; testes e serviços devem validar tipos e obrigatoriedade contra o `schema`.

### 3.3 Versionamento de layout

**Decisão MVP**: Editar um `ResumeLayout` pode afetar todos os `Resume` que o referenciam. **Evolução possível**: `schema_version` ou snapshots imutáveis — fora do MVP salvo necessidade explícita.

### 3.4 PDF (BR-3)

**Decisão**: Uma **única representação lógica** da “vitrine” alimenta HTML público e PDF (partial/presenter compartilhado).

- Geração via **service object** (ex.: `ResumePdfGenerator`), com biblioteca escolhida na implementação (ex.: HTML→PDF com **Grover**/headless Chrome, **Wicked PDF**, ou **Prawn** se não depender de HTML).
- **Docker**: se usar Chromium/Node para PDF, incluir dependências na imagem ou documentar variante de deploy.

---

## 4. Camadas da aplicação

| Camada | Responsabilidade |
|--------|-------------------|
| **Controllers** | HTTP, strong parameters, chamar `authorize`, orquestrar; **finos** (GLOBAL). |
| **Policies (Pundit)** | Quem pode index/show/edit/update/destruir recursos; escopos quando fizer sentido. |
| **Models** | Persistência, associações, validações leves; regras multi-etapa **não** concentradas no model. |
| **Services** (`app/services/`) | Validação de `field_values` + `field_visibility` contra o `schema`; gravação de `ResumeView`; geração de PDF; fluxos multi-passo. |
| **Views / partials** | Layout dashboard autenticado; formulário dinâmico; vitrine pública; partial compartilhado para HTML/PDF. |

---

## 5. Rotas e superfícies

- **Público**: `Public::ResumesController` — `show` HTML; mesmo recurso com `format: :pdf` ou rota `.pdf` (definir na implementação).
- **Profissional**: `resumes#edit/update/show` (ou equivalente) com `ResumePolicy` (apenas dono).
- **Admin**: `namespace :admin` — `users`, `resume_layouts`, `metrics`; apenas `admin` nas policies.

---

## 6. Segurança e conformidade

- Strong parameters em todos os fluxos; params de admin para `role` apenas em controllers admin.
- Queries sem interpolação insegura de SQL em strings.
- Segredos e credenciais apenas via **ambiente** (`.env` / Compose, não commitar segredos).

---

## 7. O que não entra no MVP arquitetural

- **Grape + JWT**, CQRS pesado, filas complexas — opcionais via `rails-architecture-blueprint` se o produto exigir API-first.
- **Cache Redis**, **Sidekiq** — apenas se PDF assíncrono ou outro requisito justificar.

---

## Referências

- [.agents/GLOBAL.md](.agents/GLOBAL.md)
- [.agents/rails-project-bootstrap/SKILL.md](.agents/rails-project-bootstrap/SKILL.md)
