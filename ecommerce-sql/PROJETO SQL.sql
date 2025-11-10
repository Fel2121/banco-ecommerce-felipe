-- Criação do banco de dados
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- Tabela Cliente (pode ser PF ou PJ, mas não ambos)
CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    tipo ENUM('PF', 'PJ') NOT NULL,
    cpf_cnpj VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(100),
    telefone VARCHAR(20)
);

-- Tabela Endereço
CREATE TABLE endereco (
    id_endereco INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    rua VARCHAR(100),
    numero VARCHAR(10),
    cidade VARCHAR(50),
    estado VARCHAR(50),
    cep VARCHAR(10),
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
);

-- Tabela Fornecedor
CREATE TABLE fornecedor (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cnpj VARCHAR(20) UNIQUE NOT NULL,
    telefone VARCHAR(20)
);

-- Tabela Produto
CREATE TABLE produto (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    preco DECIMAL(10,2) NOT NULL,
    estoque INT NOT NULL,
    id_fornecedor INT NOT NULL,
    FOREIGN KEY (id_fornecedor) REFERENCES fornecedor(id_fornecedor)
);

-- Tabela Pedido
CREATE TABLE pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    data_pedido DATE NOT NULL,
    status_pedido ENUM('Pendente','Enviado','Entregue','Cancelado') DEFAULT 'Pendente',
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
);

-- Tabela Item_Pedido (ligação N:N entre pedido e produto)
CREATE TABLE item_pedido (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido),
    FOREIGN KEY (id_produto) REFERENCES produto(id_produto)
);

-- Tabela Pagamento (um pedido pode ter mais de uma forma de pagamento)
CREATE TABLE pagamento (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    tipo_pagamento ENUM('Cartão','Pix','Boleto','Transferência') NOT NULL,
    valor DECIMAL(10,2),
    FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido)
);

-- Tabela Entrega
CREATE TABLE entrega (
    id_entrega INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    status_entrega ENUM('Aguardando','Em transporte','Entregue') DEFAULT 'Aguardando',
    codigo_rastreio VARCHAR(50),
    FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido)
);

-- Inserindo dados para testes
INSERT INTO cliente (nome, tipo, cpf_cnpj, email, telefone)
VALUES 
('Felipe Silva', 'PF', '12345678900', 'felipe@email.com', '42999999999'),
('Loja do João', 'PJ', '11222333444455', 'contato@lojajoao.com', '41988887777');

INSERT INTO fornecedor (nome, cnpj, telefone)
VALUES 
('Fornecedor Tech', '99887766554433', '41999998888'),
('Papelaria Online', '11221122334455', '41988886666');

INSERT INTO produto (nome, preco, estoque, id_fornecedor)
VALUES 
('Mouse Gamer', 150.00, 20, 1),
('Teclado Mecânico', 300.00, 15, 1),
('Caderno', 25.00, 50, 2);

INSERT INTO pedido (id_cliente, data_pedido, status_pedido)
VALUES 
(1, '2025-10-01', 'Enviado'),
(2, '2025-10-05', 'Pendente'),
(1, '2025-10-07', 'Entregue');

INSERT INTO item_pedido (id_pedido, id_produto, quantidade)
VALUES 
(1, 1, 2),
(1, 2, 1),
(2, 3, 5),
(3, 1, 1);

INSERT INTO pagamento (id_pedido, tipo_pagamento, valor)
VALUES 
(1, 'Cartão', 600.00),
(2, 'Pix', 125.00),
(3, 'Cartão', 150.00);

INSERT INTO entrega (id_pedido, status_entrega, codigo_rastreio)
VALUES 
(1, 'Em transporte', 'BR123456789'),
(2, 'Aguardando', 'BR987654321'),
(3, 'Entregue', 'BR112233445');
USE ecommerce;

-- 1️⃣ Quantos pedidos foram feitos por cada cliente
SELECT 
    c.nome AS cliente, 
    COUNT(p.id_pedido) AS total_pedidos
FROM cliente c
JOIN pedido p ON c.id_cliente = p.id_cliente
GROUP BY c.nome;

-- 2️⃣ Relação de produtos, fornecedores e estoques
SELECT 
    p.nome AS produto, 
    f.nome AS fornecedor, 
    p.estoque
FROM produto p
JOIN fornecedor f ON p.id_fornecedor = f.id_fornecedor;

-- 3️⃣ Valor total de cada pedido (atributo derivado)
SELECT 
    p.id_pedido, 
    SUM(ip.quantidade * pr.preco) AS total_pedido
FROM pedido p
JOIN item_pedido ip ON p.id_pedido = ip.id_pedido
JOIN produto pr ON ip.id_produto = pr.id_produto
GROUP BY p.id_pedido;

-- 4️⃣ Clientes com mais de 1 pedido (HAVING)
SELECT 
    c.nome AS cliente, 
    COUNT(p.id_pedido) AS total_pedidos
FROM cliente c
JOIN pedido p ON c.id_cliente = p.id_cliente
GROUP BY c.nome
HAVING total_pedidos > 1;

-- 5️⃣ Pedidos e status de entrega (JOIN múltiplo + total do pedido)
SELECT DISTINCT 
    c.nome AS cliente,
    p.id_pedido,
    e.status_entrega,
    e.codigo_rastreio,
    (
        SELECT SUM(ip.quantidade * pr.preco)
        FROM item_pedido ip
        JOIN produto pr ON ip.id_produto = pr.id_produto
        WHERE ip.id_pedido = p.id_pedido
    ) AS total_pedido
FROM cliente c
JOIN pedido p ON c.id_cliente = p.id_cliente
JOIN entrega e ON p.id_pedido = e.id_pedido
ORDER BY p.id_pedido;
