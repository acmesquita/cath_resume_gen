# cath_resume_gen

Sistema de gerenciamento de currículos em Ruby on Rails: o **profissional** preenche dados conforme **layouts** definidos pelo **admin**; **visitantes** visualizam o currículo publicamente; o **admin** gerencia usuários, layouts e acompanha **métricas** (usuários e visualizações). A **visão pública** pode ser **exportada em PDF** com o mesmo conteúdo exibido no HTML.

Este repositório segue o bootstrap descrito em [.agents/rails-project-bootstrap/SKILL.md](.agents/rails-project-bootstrap/SKILL.md) e as convenções em [.agents/GLOBAL.md](.agents/GLOBAL.md).

---

## Objetivo do projeto

- Permitir que um profissional mantenha **um único currículo** online, estruturado por um **layout** (template) criado pelo admin.
- Expor uma **URL pública** (por `slug`) para leitura do currículo **publicado**, respeitando **quais campos aparecem ou não** na vitrine.
- Oferecer ao admin **gestão de usuários**, **gestão de layouts** e **painel de métricas** agregadas.
- Garantir **paridade** entre a página HTML pública e o **PDF** exportado (mesmos campos visíveis).

---

## Atores

| Ator | Papel |
|------|--------|
| **Profissional** | Usuário com role `guest` (convenção das skills). Possui no máximo **um** `Resume`. |
| **Admin** | Usuário com role `admin`. Gerencia usuários, layouts e métricas. |
| **Visitante** | Não autenticado. Acessa apenas rotas públicas do currículo (HTML e PDF). |

---

## Regras de negócio (destaque)

1. **Um currículo por profissional (BR-1)**  
   No máximo um registro `Resume` por `User` (profissional). Garantir com `UNIQUE` em `resumes.user_id`, associação `has_one` e rotas que não permitam segundo currículo.

2. **Visibilidade por campo na vitrine (BR-2)**  
   Para cada campo do layout, o profissional define se o campo **aparece** na página pública. Valores continuam armazenados em `field_values`; a vitrine usa também `field_visibility` (JSONB). Campos ocultos não aparecem para visitantes na HTML pública (recomenda-se que o **preview** do próprio profissional seja fiel à vitrine — WYSIWYG).

3. **PDF alinhado à vitrine (BR-3)**  
   O PDF deve refletir a **mesma** combinação de `schema`, `field_values` e `field_visibility` que a página pública (apenas campos **visíveis**).

---

## Funcionalidades (MVP)

### Autenticação

- Cadastro público cria apenas usuários `guest`; `role` não vem de parâmetros externos.
- Login, logout e (recomendado) recuperação de senha via Devise.
- Rotas protegidas com `authenticate_user!`; autorização com Pundit (403 ou redirecionamento conforme configuração).

### Profissional

- Criar ou acessar o **único** currículo (criação lazy na primeira edição é aceitável).
- Escolher um `ResumeLayout` **ativo**; alterar layout pode exigir confirmação ou limpeza de chaves incompatíveis (definir na implementação).
- Formulário de edição **gerado a partir do `schema`** do layout (tipos, labels, obrigatoriedade).
- Preencher `field_values` e `field_visibility` (toggle por campo na vitrine).
- Definir `slug` único e marcar `published`.
- Opcional: preview do currículo; exportar **PDF** da mesma visão pública (publicado + campos visíveis), autorizado por `ResumePolicy`.

### Público (visitante)

- Ver currículo em **HTML** sem login (`/r/:slug` ou rota equivalente), apenas se `published`.
- Registrar **visualizações** (`ResumeView`) na carga da página **HTML** pública quando o visitante **não** é o dono do currículo nem **admin**. **PDF não conta** como visualização (paridade de conteúdo com a vitrine, métrica só na página HTML).
- Baixar **PDF** com o mesmo conteúdo da vitrine (`format` PDF ou rota `.pdf`).

### Admin

- **Usuários**: CRUD completo (email, role, senha) conforme skill `rails-admin-users-crud` (não apagar a si mesmo; opcionalmente impedir remover o último admin).
- **Layouts**: CRUD de `ResumeLayout` (`name`, `description`, `schema` JSON, `active`). Validar estrutura do `schema` ao salvar.
- **Métricas**: totais de usuários (definir: só `guest` ou todos) e de visualizações; filtro opcional últimos 30 dias; apenas `admin`.

---

## Requisitos não funcionais

- **Autorização no servidor** com Pundit em todas as ações sensíveis.
- **I18n** para strings visíveis ao usuário.
- **Tempo** com APIs conscientes de fuso (`Time.current`).
- **Segurança**: strong parameters; segredos e DB via variáveis de ambiente.
- **Qualidade**: testes ou checklist após marcos; estilo alinhado a `rails-style-guide-project` quando aplicado.
- **Performance (MVP)**: índice em `slug`; índices em `resume_views` para métricas.
- **PDF**: tempo de geração limitado; assíncrono pode ser evolução se necessário.

---

## Fora do escopo (MVP)

- Conteúdo multilíngue **por campo** do currículo (apenas locale da UI).
- Layout de PDF **diferente** do HTML público (BR-3 exige paridade).
- Domínios customizados, e-mails automáticos a visitantes.
- Analytics avançado (funis, mapas).
- API REST separada (Grape) salvo decisão futura de `rails-architecture-blueprint`.

---

## Decisões registradas (MVP)

- **PDF e `ResumeView`:** download/visualização em PDF **não** incrementa contagem de `ResumeView` (só a página HTML pública, excluindo dono e admin). Detalhe em “Público (visitante)” acima.

## Documentação adicional

- [ARQUITETURA.md](ARQUITETURA.md) — decisões arquiteturais.
- [ROADMAP.md](ROADMAP.md) — roadmap de implementação.

---

## Referências internas

- Bootstrap da stack: [.agents/rails-project-bootstrap/SKILL.md](.agents/rails-project-bootstrap/SKILL.md)
- Convenções globais: [.agents/GLOBAL.md](.agents/GLOBAL.md)
