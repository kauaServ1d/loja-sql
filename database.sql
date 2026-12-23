-- ============================================================
-- Loja SQL — banco de dados de uma loja (projeto escolar)
-- Autor: Kauã Silva de Souza Levino
-- MySQL 8 / MariaDB — importar no phpMyAdmin, HeidiSQL ou terminal
-- ============================================================
-- Versão melhorada do exercício original, que tinha uma única
-- tabela "vendas" com o nome do produto repetido em cada linha.
-- Agora o banco é normalizado: clientes, produtos, vendas e
-- itens_venda, ligados por chaves estrangeiras.
-- ============================================================

CREATE DATABASE IF NOT EXISTS loja
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE loja;

-- Permite importar o arquivo de novo sem erro (apaga na ordem certa)
DROP TABLE IF EXISTS itens_venda;
DROP TABLE IF EXISTS vendas;
DROP TABLE IF EXISTS produtos;
DROP TABLE IF EXISTS clientes;

-- ------------------------------------------------------------
-- Clientes da loja
-- ------------------------------------------------------------
CREATE TABLE clientes (
    id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome       VARCHAR(100) NOT NULL,
    email      VARCHAR(150) NOT NULL UNIQUE,
    telefone   VARCHAR(20)  NULL,
    criado_em  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- Produtos vendidos pela loja
-- ------------------------------------------------------------
CREATE TABLE produtos (
    id        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome      VARCHAR(100)   NOT NULL UNIQUE,
    categoria VARCHAR(50)    NOT NULL DEFAULT 'Informática',
    preco     DECIMAL(10, 2) NOT NULL CHECK (preco >= 0),
    estoque   INT            NOT NULL DEFAULT 0 CHECK (estoque >= 0)
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- Vendas (o cabeçalho de cada compra)
-- ------------------------------------------------------------
CREATE TABLE vendas (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    cliente_id      INT UNSIGNED NOT NULL,
    data_venda      DATE NOT NULL,
    forma_pagamento ENUM('Pix', 'Cartão de crédito', 'Cartão de débito', 'Dinheiro')
                    NOT NULL DEFAULT 'Pix',
    CONSTRAINT fk_vendas_cliente
        FOREIGN KEY (cliente_id) REFERENCES clientes (id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    INDEX idx_vendas_data (data_venda),
    INDEX idx_vendas_cliente (cliente_id)
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- Itens de cada venda (um produto por linha)
-- O total é uma coluna gerada: o banco calcula sozinho
-- quantidade * valor_unitario, sem risco de digitar errado.
-- No exercício original, 30 mouses a R$ 20,00 estavam com
-- total de R$ 1.000,00 (o correto é R$ 600,00).
-- ------------------------------------------------------------
CREATE TABLE itens_venda (
    id             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    venda_id       INT UNSIGNED NOT NULL,
    produto_id     INT UNSIGNED NOT NULL,
    quantidade     INT NOT NULL CHECK (quantidade > 0),
    valor_unitario DECIMAL(10, 2) NOT NULL CHECK (valor_unitario >= 0),
    total          DECIMAL(12, 2)
                   GENERATED ALWAYS AS (quantidade * valor_unitario) STORED,
    CONSTRAINT fk_itens_venda
        FOREIGN KEY (venda_id) REFERENCES vendas (id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_itens_produto
        FOREIGN KEY (produto_id) REFERENCES produtos (id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    INDEX idx_itens_venda (venda_id),
    INDEX idx_itens_produto (produto_id)
) ENGINE = InnoDB;

-- ============================================================
-- Dados de exemplo (fictícios, só para testar as consultas)
-- ============================================================

INSERT INTO clientes (nome, email, telefone) VALUES
    ('Ana Souza',    'ana.souza@exemplo.com',    '(19) 90000-0001'),
    ('Bruno Lima',   'bruno.lima@exemplo.com',   '(19) 90000-0002'),
    ('Carla Mendes', 'carla.mendes@exemplo.com', '(19) 90000-0003'),
    ('Diego Rocha',  'diego.rocha@exemplo.com',  '(19) 90000-0004');

INSERT INTO produtos (nome, categoria, preco, estoque) VALUES
    ('Mouse',        'Informática',  20.00, 120),
    ('Teclado',      'Informática',  45.00,  80),
    ('Monitor',      'Informática', 650.00,  15),
    ('Headset',      'Áudio',       150.00,   8),
    ('Cadeira Gamer','Móveis',      899.00,   4),
    ('Webcam',       'Informática', 180.00,  25);

-- As 4 primeiras vendas são as do exercício original (2026-03-20),
-- agora ligadas a clientes e produtos, com o total calculado certo.
INSERT INTO vendas (cliente_id, data_venda, forma_pagamento) VALUES
    (1, '2026-03-20', 'Pix'),
    (2, '2026-03-20', 'Cartão de crédito'),
    (3, '2026-03-20', 'Pix'),
    (4, '2026-03-20', 'Dinheiro'),
    (1, '2026-03-21', 'Pix'),
    (2, '2026-03-22', 'Cartão de débito'),
    (3, '2026-04-02', 'Cartão de crédito'),
    (1, '2026-04-05', 'Pix');

INSERT INTO itens_venda (venda_id, produto_id, quantidade, valor_unitario) VALUES
    (1, 1, 50,  20.00),  -- 50 mouses  = R$ 1.000,00
    (2, 2, 20,  45.00),  -- 20 teclados = R$   900,00
    (3, 1, 30,  20.00),  -- 30 mouses  = R$   600,00 (corrigido)
    (4, 2, 20,  45.00),  -- 20 teclados = R$   900,00
    (5, 3,  2, 650.00),  -- 2 monitores
    (5, 1,  2,  20.00),  -- venda com mais de um produto
    (6, 4,  3, 150.00),  -- 3 headsets
    (7, 5,  1, 899.00),  -- 1 cadeira gamer
    (8, 2,  5,  45.00);  -- 5 teclados
