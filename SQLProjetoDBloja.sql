-- 1. Cria e acessa o schema
CREATE SCHEMA IF NOT EXISTS loja_db;
USE loja_db;

-- 2. Criação das tabelas e constraints
CREATE TABLE IF NOT EXISTS categoria (
    id_categoria INT UNSIGNED AUTO_INCREMENT NOT NULL,
    nome_categoria VARCHAR(80) NOT NULL,
    CONSTRAINT pk_categoria_id PRIMARY KEY (id_categoria),
    CONSTRAINT uq_nome_categoria UNIQUE (nome_categoria)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS clientes (
    id_cliente INT UNSIGNED AUTO_INCREMENT NOT NULL,
    nome_cliente VARCHAR(80) NOT NULL,
    CONSTRAINT pk_cliente_id PRIMARY KEY (id_cliente)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS produtos (
    id_produto INT UNSIGNED AUTO_INCREMENT NOT NULL,
    nome VARCHAR(80) NOT NULL,
    estoque INT UNSIGNED NOT NULL DEFAULT 0,
    ativo BOOLEAN NOT NULL DEFAULT true,
    id_categoria INT UNSIGNED NOT NULL,
    CONSTRAINT pk_produto_id PRIMARY KEY (id_produto),
    CONSTRAINT fk_categoria_produto FOREIGN KEY (id_categoria) REFERENCES categoria (id_categoria)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pedidos (
    id_pedido INT UNSIGNED AUTO_INCREMENT NOT NULL,
    data_pedido TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status_pedido VARCHAR(80) NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL,
    id_cliente INT UNSIGNED NOT NULL,
    CONSTRAINT pk_pedido_id PRIMARY KEY (id_pedido),
    CONSTRAINT fk_cliente_id FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente),
    CONSTRAINT chk_valor_total CHECK (valor_total >= 0)
) ENGINE=InnoDB;

-- 3. ALTER TABLE (Adição de colunas)
ALTER TABLE clientes ADD COLUMN telefone VARCHAR(20);
ALTER TABLE produtos ADD COLUMN preco DECIMAL(10,2) NOT NULL DEFAULT 0.00;

-- 4. Inserção de dados (Respeitando a ordem de dependência)
INSERT INTO categoria (nome_categoria) VALUES 
("Eletrônicos"), ("Beleza"), ("Saúde");

INSERT INTO clientes (nome_cliente, telefone) VALUES 
("Daniel", "556198631234"),
("João da Silva", "559998765765");

INSERT INTO produtos (nome, estoque, id_categoria) VALUES 
("Celular Samsung", 31, 1), 
("Playstation 5", 13, 1),   
("Shampoo 2 em 1", 98, 2),  
("Dorflex", 123, 3);

INSERT INTO pedidos (status_pedido, valor_total, id_cliente) VALUES 
('Pago', 4500.00, 1),
('Pendente', 850.50, 2),
('Entregue', 120.00, 1);

-- 5. Atualização segura com chave primária
UPDATE produtos SET preco = 3500.00 WHERE id_produto = 1;

-- 6. Teste transacional
START TRANSACTION;
UPDATE produtos SET preco = 9999.00 WHERE id_produto = 1;
ROLLBACK; -- Desfaz a alteração. Para confirmar, usaríamos COMMIT;

-- 7. DCL (Controle de Acesso e Papéis)
CREATE ROLE IF NOT EXISTS administrador;
CREATE ROLE IF NOT EXISTS operador;
CREATE ROLE IF NOT EXISTS consulta;

GRANT ALL PRIVILEGES ON loja_db.* TO administrador;
GRANT SELECT, INSERT, UPDATE ON loja_db.* TO operador;
GRANT SELECT ON loja_db.* TO consulta;

-- 8. Validações Finais (Descomente uma por vez para testar os erros)

-- Falha: id_categoria 999 não existe (viola FOREIGN KEY)
-- INSERT INTO produtos (nome, estoque, id_categoria) VALUES ('Fone', 50, 999); 

-- Falha: O nome "Eletrônicos" já está cadastrado (viola UNIQUE)
-- INSERT INTO categoria (nome_categoria) VALUES ('Eletrônicos');

-- Falha: Safe mode bloqueia update sem WHERE
-- UPDATE produtos SET preco = 10.00;

-- Falha: Valor não pode ser negativo (viola CHECK valor_total >= 0)
-- INSERT INTO pedidos (status_pedido, valor_total, id_cliente) VALUES ('Pago', -50.00, 1);