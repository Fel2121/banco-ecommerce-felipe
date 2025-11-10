# 💻 Projeto SQL — Banco de Dados E-commerce

Este projeto implementa um **banco de dados relacional para um sistema de e-commerce**, com tabelas completas para clientes, pedidos, produtos, fornecedores, pagamentos e entregas.  
Foi desenvolvido como parte de um trabalho acadêmico para a disciplina de Banco de Dados, utilizando **MySQL**.

---

## 🧱 Estrutura do banco de dados

### Entidades principais:
- **cliente** — pessoas físicas e jurídicas (PF/PJ)
- **endereco** — endereços vinculados aos clientes
- **fornecedor** — empresas fornecedoras de produtos
- **produto** — catálogo de produtos disponíveis
- **pedido** — pedidos realizados pelos clientes
- **item_pedido** — ligação entre pedidos e produtos
- **pagamento** — formas de pagamento dos pedidos
- **entrega** — controle de status e código de rastreio

---

## ⚙️ Como executar o projeto

### 1️⃣ Passo — Executar o script SQL
Abra o MySQL Workbench ou o terminal do MySQL e rode o script:

```sql
SOURCE 'C:/projetos/ecommerce-sql/PROJETO SQL.sql';
