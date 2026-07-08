-- Alunos:
-- - Lucas Henrique Lopes Costa
-- - Thiago Lima Pereira
-- - Pedro Gonçalves Costa Melo
-- - André Araújo Mendonça
-- - Gustavo Jesus Teodoro

CREATE TABLE categorias (
    id_categoria   SERIAL PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE autores (
    id_autor       SERIAL PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    email          VARCHAR(100) UNIQUE
);

CREATE TABLE livros (
    id_livro              SERIAL PRIMARY KEY,
    titulo                VARCHAR(150) NOT NULL,
    isbn                  VARCHAR(20)  NOT NULL UNIQUE,
    ano_publicacao        INT          CHECK (ano_publicacao BETWEEN 1450 AND EXTRACT(YEAR FROM CURRENT_DATE)),
    id_categoria          INT          REFERENCES categorias(id_categoria) ON UPDATE CASCADE ON DELETE RESTRICT,
    quantidade_disponivel INT          NOT NULL DEFAULT 0 CHECK (quantidade_disponivel >= 0),
    created_at            TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE livro_autor (
    id_livro INT NOT NULL REFERENCES livros(id_livro)  ON UPDATE CASCADE ON DELETE CASCADE,
    id_autor INT NOT NULL REFERENCES autores(id_autor) ON UPDATE CASCADE ON DELETE RESTRICT,
    PRIMARY KEY (id_livro, id_autor)
);

CREATE TABLE usuarios (
    id_usuario SERIAL PRIMARY KEY,
    nome       VARCHAR(100) NOT NULL,
    email      VARCHAR(100) NOT NULL UNIQUE,
    telefone   VARCHAR(20),
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE emprestimos (
    id_emprestimo            SERIAL PRIMARY KEY,
    id_livro                 INT  NOT NULL REFERENCES livros(id_livro)     ON UPDATE CASCADE ON DELETE RESTRICT,
    id_usuario               INT  NOT NULL REFERENCES usuarios(id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT,
    data_emprestimo          DATE NOT NULL,
    data_prevista_devolucao  DATE NOT NULL,
    data_devolucao           DATE,
    status                   VARCHAR(20) NOT NULL
        CHECK (status IN ('ativo','devolvido','atrasado','cancelado')),
    CHECK (data_prevista_devolucao >= data_emprestimo),
    CHECK (data_devolucao IS NULL OR data_devolucao >= data_emprestimo)
);

CREATE INDEX idx_emp_livro            ON emprestimos(id_livro);
CREATE INDEX idx_emp_usuario_data     ON emprestimos(id_usuario, data_emprestimo DESC);
CREATE INDEX idx_emp_abertos          ON emprestimos(data_devolucao) WHERE data_devolucao IS NULL;
CREATE INDEX idx_livros_categoria     ON livros(id_categoria);
CREATE INDEX idx_livros_titulo        ON livros(titulo);