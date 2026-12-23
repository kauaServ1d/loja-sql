-- ============================================================
-- Loja SQL — consultas de exemplo (todas comentadas)
-- Rode depois de importar o database.sql
-- ============================================================

USE loja;

-- ------------------------------------------------------------
-- 1) Listar tudo (o SELECT * do exercício original)
-- ------------------------------------------------------------
SELECT * FROM clientes;
SELECT * FROM produtos;
SELECT * FROM vendas;
SELECT * FROM itens_venda;

-- ------------------------------------------------------------
-- 2) As funções de agregação do exercício original
--    No original era preciso CAST porque a quantidade era
--    tratada como texto; aqui a coluna já é INT, então o
--    CAST não é mais necessário.
-- ------------------------------------------------------------

-- Quantas vezes o Mouse foi vendido (linhas de venda)
SELECT COUNT(*) AS vezes_vendido
FROM itens_venda iv
JOIN produtos p ON p.id = iv.produto_id
WHERE p.nome = 'Mouse';

-- Quantos mouses foram vendidos no total (soma das quantidades)
SELECT SUM(iv.quantidade) AS total_mouses
FROM itens_venda iv
JOIN produtos p ON p.id = iv.produto_id
WHERE p.nome = 'Mouse';

-- Maior e menor quantidade de mouses em uma única venda
SELECT MAX(iv.quantidade) AS maior_venda,
       MIN(iv.quantidade) AS menor_venda
FROM itens_venda iv
JOIN produtos p ON p.id = iv.produto_id
WHERE p.nome = 'Mouse';

-- Média de mouses por venda
SELECT AVG(iv.quantidade) AS media_por_venda
FROM itens_venda iv
JOIN produtos p ON p.id = iv.produto_id
WHERE p.nome = 'Mouse';

-- ------------------------------------------------------------
-- 3) Detalhe das vendas com JOIN (quem comprou o quê)
-- ------------------------------------------------------------
SELECT v.id            AS venda,
       v.data_venda,
       c.nome          AS cliente,
       p.nome          AS produto,
       iv.quantidade,
       iv.valor_unitario,
       iv.total,
       v.forma_pagamento
FROM vendas v
JOIN clientes    c  ON c.id  = v.cliente_id
JOIN itens_venda iv ON iv.venda_id = v.id
JOIN produtos    p  ON p.id  = iv.produto_id
ORDER BY v.data_venda, v.id;

-- ------------------------------------------------------------
-- 4) Total de cada venda (somando os itens)
-- ------------------------------------------------------------
SELECT v.id AS venda,
       v.data_venda,
       c.nome AS cliente,
       SUM(iv.total) AS total_venda
FROM vendas v
JOIN clientes    c  ON c.id = v.cliente_id
JOIN itens_venda iv ON iv.venda_id = v.id
GROUP BY v.id, v.data_venda, c.nome
ORDER BY v.id;

-- ------------------------------------------------------------
-- 5) Relatórios de faturamento
-- ------------------------------------------------------------

-- Faturamento por dia
SELECT v.data_venda,
       COUNT(DISTINCT v.id) AS qtd_vendas,
       SUM(iv.total)        AS faturamento
FROM vendas v
JOIN itens_venda iv ON iv.venda_id = v.id
GROUP BY v.data_venda
ORDER BY v.data_venda;

-- Faturamento por mês
SELECT DATE_FORMAT(v.data_venda, '%Y-%m') AS mes,
       SUM(iv.total) AS faturamento
FROM vendas v
JOIN itens_venda iv ON iv.venda_id = v.id
GROUP BY mes
ORDER BY mes;

-- Faturamento por forma de pagamento
SELECT v.forma_pagamento,
       COUNT(DISTINCT v.id) AS qtd_vendas,
       SUM(iv.total)        AS faturamento
FROM vendas v
JOIN itens_venda iv ON iv.venda_id = v.id
GROUP BY v.forma_pagamento
ORDER BY faturamento DESC;

-- Ticket médio (valor médio de uma venda)
SELECT AVG(total_venda) AS ticket_medio
FROM (
    SELECT SUM(iv.total) AS total_venda
    FROM vendas v
    JOIN itens_venda iv ON iv.venda_id = v.id
    GROUP BY v.id
) AS totais;

-- ------------------------------------------------------------
-- 6) Produtos: mais vendidos, faturamento e estoque
-- ------------------------------------------------------------

-- Ranking de produtos mais vendidos (quantidade e faturamento)
SELECT p.nome,
       SUM(iv.quantidade) AS qtd_vendida,
       SUM(iv.total)      AS faturamento
FROM produtos p
JOIN itens_venda iv ON iv.produto_id = p.id
GROUP BY p.id, p.nome
ORDER BY qtd_vendida DESC;

-- Produtos que nunca foram vendidos (LEFT JOIN + IS NULL)
SELECT p.nome, p.estoque
FROM produtos p
LEFT JOIN itens_venda iv ON iv.produto_id = p.id
WHERE iv.id IS NULL;

-- Estoque baixo (menos de 10 unidades) — hora de repor
SELECT nome, categoria, preco, estoque
FROM produtos
WHERE estoque < 10
ORDER BY estoque ASC;

-- Valor parado em estoque por categoria
SELECT categoria,
       SUM(preco * estoque) AS valor_em_estoque
FROM produtos
GROUP BY categoria
ORDER BY valor_em_estoque DESC;

-- ------------------------------------------------------------
-- 7) Clientes que mais compraram
-- ------------------------------------------------------------
SELECT c.nome,
       COUNT(DISTINCT v.id) AS qtd_compras,
       SUM(iv.total)        AS total_gasto
FROM clientes c
JOIN vendas      v  ON v.cliente_id = c.id
JOIN itens_venda iv ON iv.venda_id = v.id
GROUP BY c.id, c.nome
ORDER BY total_gasto DESC;

-- ------------------------------------------------------------
-- 8) Filtros úteis
-- ------------------------------------------------------------

-- Vendas de um período
SELECT v.id, v.data_venda, c.nome AS cliente, SUM(iv.total) AS total
FROM vendas v
JOIN clientes    c  ON c.id = v.cliente_id
JOIN itens_venda iv ON iv.venda_id = v.id
WHERE v.data_venda BETWEEN '2026-03-20' AND '2026-03-31'
GROUP BY v.id, v.data_venda, c.nome
ORDER BY v.data_venda;

-- Produtos de uma categoria acima de um preço
SELECT nome, preco, estoque
FROM produtos
WHERE categoria = 'Informática'
  AND preco > 100
ORDER BY preco DESC;

-- Buscar produto pelo começo do nome
SELECT nome, preco, estoque
FROM produtos
WHERE nome LIKE 'M%';
