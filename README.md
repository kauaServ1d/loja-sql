# 🛒 Loja SQL

Banco de dados de uma loja em **MySQL**, criado na disciplina de **Modelagem e Desenvolvimento de Banco de Dados**, do professor **Rafael Vainisckas Lapreza**, no curso Técnico em Desenvolvimento de Sistemas e depois melhorado com modelagem normalizada.

O exercício original tinha uma única tabela `vendas`, com o nome do produto repetido em cada linha e o total digitado à mão. Esta versão separa o banco em **clientes, produtos, vendas e itens da venda**, ligados por chaves estrangeiras — do jeito que um sistema de loja de verdade é modelado.

## 🗂️ Modelagem

```
clientes 1 ──── N vendas 1 ──── N itens_venda N ──── 1 produtos
```

| Tabela | O que guarda |
|---|---|
| `clientes` | Nome, e-mail (único) e telefone de quem compra |
| `produtos` | Nome (único), categoria, preço e estoque |
| `vendas` | Cabeçalho de cada compra: cliente, data e forma de pagamento |
| `itens_venda` | Cada produto dentro de uma venda: quantidade, valor unitário e total calculado pelo banco |

### Relacionamentos

- Um **cliente** pode fazer várias **vendas** (1:N).
- Uma **venda** pode ter vários **itens** (1:N) — por isso uma compra com monitor + mouse vira uma venda com duas linhas de item.
- Cada **item** aponta para um **produto** (N:1), sem repetir o nome do produto em cada venda.

### Decisões da modelagem

- **Total calculado pelo banco**: `total` é uma coluna gerada (`GENERATED ALWAYS AS quantidade * valor_unitario`), então é impossível digitar um total errado. No exercício original, 30 mouses a R$ 20,00 estavam com total de R$ 1.000,00 — o correto, R$ 600,00, agora é calculado automaticamente.
- **Preço guardado no item**: o `valor_unitario` fica na venda, não só no produto. Assim, se o preço do mouse mudar amanhã, as vendas antigas continuam com o valor da época.
- **Constraints**: `CHECK` impede preço/estoque negativos e quantidade zero; `UNIQUE` impede e-mail e produto duplicados; as chaves estrangeiras impedem venda sem cliente ou item sem produto.
- **Charset `utf8mb4`**: acentos e emojis funcionam sem problema.

## 📁 Arquivos

| Arquivo | Conteúdo |
|---|---|
| `database.sql` | Criação do banco, das 4 tabelas e dos dados de exemplo (fictícios) |
| `consultas.sql` | Consultas comentadas: agregações, JOINs, relatórios de faturamento, ranking de produtos, estoque baixo e filtros |

## ▶️ Como rodar

### No XAMPP (phpMyAdmin)

1. Abra o XAMPP e inicie o **MySQL**.
2. Acesse `http://localhost/phpmyadmin`.
3. Vá em **Importar**, escolha o arquivo `database.sql` e clique em **Executar**.
4. Depois, abra a aba **SQL**, cole as consultas do `consultas.sql` e execute uma de cada vez.

### No HeidiSQL

1. Conecte no seu servidor MySQL local.
2. Menu **Arquivo → Executar arquivo SQL** e selecione o `database.sql`.
3. Abra o `consultas.sql` em uma nova aba de consulta e execute com **F9**.

### No terminal

```bash
mysql -u root -p < database.sql
mysql -u root -p loja < consultas.sql
```

> O `database.sql` pode ser importado de novo quando quiser: ele apaga as tabelas na ordem certa e recria tudo com os dados de exemplo.

## 🔍 Exemplos de consulta

Produtos mais vendidos, com quantidade e faturamento:

```sql
SELECT p.nome,
       SUM(iv.quantidade) AS qtd_vendida,
       SUM(iv.total)      AS faturamento
FROM produtos p
JOIN itens_venda iv ON iv.produto_id = p.id
GROUP BY p.id, p.nome
ORDER BY qtd_vendida DESC;
```

Faturamento por dia:

```sql
SELECT v.data_venda,
       COUNT(DISTINCT v.id) AS qtd_vendas,
       SUM(iv.total)        AS faturamento
FROM vendas v
JOIN itens_venda iv ON iv.venda_id = v.id
GROUP BY v.data_venda
ORDER BY v.data_venda;
```

As funções do exercício original (`COUNT`, `SUM`, `MAX`, `MIN`, `AVG`) continuam no `consultas.sql`, agora com `JOIN` — e sem o `CAST`, que não é mais necessário porque a quantidade já é uma coluna numérica.

## 🛠️ Tecnologias

- MySQL 8 / MariaDB (InnoDB, utf8mb4)
- SQL: DDL, DML, JOIN, GROUP BY, funções de agregação, coluna gerada, constraints

## 👤 Autor

**Kauã Silva de Souza Levino** — Técnico em Desenvolvimento de Sistemas

- GitHub: https://github.com/kauaServ1d
- LinkedIn: https://www.linkedin.com/in/kauã-silva-de-souza-levino-679a1b322

> Projeto de estudo: os clientes, produtos e vendas dos dados de exemplo são fictícios.
