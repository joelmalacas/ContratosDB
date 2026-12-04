/* =====================================================================
   TP1 - CBD - Complementos de Bases de Dados, CREATE TABLE
   ===================================================================== */
CREATE TABLE IF NOT EXISTS NUTS (
    codigo_nuts     VARCHAR2(10),
    designacao      VARCHAR2(200),
    CONSTRAINT PK_NUTS PRIMARY KEY (codigo_nuts)
);

CREATE TABLE IF NOT EXISTS PAIS (
    codigo_pais     VARCHAR2(3),
    designacao      VARCHAR2(100),
    CONSTRAINT PK_PAIS PRIMARY KEY (codigo_pais)
);

CREATE TABLE IF NOT EXISTS LOCAL_EXECUCAO (
    id_local_execucao   NUMBER(10),
    descricao           VARCHAR2(500),
    CONSTRAINT PK_LOCAL_EXECUCAO PRIMARY KEY (id_local_execucao)
);

CREATE TABLE IF NOT EXISTS TIPO_CONTRATO (
    id_tipo_contrato    NUMBER(10),
    designacao          VARCHAR2(150),
    CONSTRAINT PK_TIPO_CONTRATO PRIMARY KEY (id_tipo_contrato)
);

CREATE TABLE IF NOT EXISTS CPV (
    codigo_cpv      VARCHAR2(10),
    descricao       VARCHAR2(500),
    CONSTRAINT PK_CPV PRIMARY KEY (codigo_cpv)
);

CREATE TABLE IF NOT EXISTS TIPO_PROCEDIMENTO (
    id_tipo_procedimento    NUMBER(10),
    designacao              VARCHAR2(150),
    CONSTRAINT PK_TIPO_PROCEDIMENTO PRIMARY KEY (id_tipo_procedimento)
);

CREATE TABLE IF NOT EXISTS ENTIDADE (
    id_entidade             NUMBER(10),
    identificador_fiscal    VARCHAR2(50),
    designacao              VARCHAR2(300) NOT NULL,
    codigo_pais             VARCHAR2(3),
    codigo_nuts             VARCHAR2(10),
    pme                     varchar2(1) DEFAULT NULL CONSTRAINT estado_pme CHECK (pme IN ('S', 'N')),
    CONSTRAINT PK_ENTIDADE PRIMARY KEY (id_entidade),
    CONSTRAINT FK_ENTIDADE_TB_PAIS FOREIGN KEY (codigo_pais)
        REFERENCES PAIS (codigo_pais),
    CONSTRAINT FK_ENTIDADE_TB_NUTS FOREIGN KEY (codigo_nuts)
        REFERENCES NUTS (codigo_nuts)
);

CREATE UNIQUE INDEX IF NOT EXISTS UX_ENTIDADE_PAIS_ID_FISCAL ON ENTIDADE (
    CASE WHEN identificador_fiscal IS NOT NULL THEN codigo_pais          END,
    CASE WHEN identificador_fiscal IS NOT NULL THEN identificador_fiscal END
);

CREATE TABLE IF NOT EXISTS PROCEDIMENTO (
    id_procedimento         NUMBER(10),
    id_tipo_procedimento    NUMBER(10),
    centralizado            VARCHAR2(1),
    compra_conjunta         VARCHAR2(1),
    CONSTRAINT PK_PROCEDIMENTO PRIMARY KEY (id_procedimento),
    CONSTRAINT CHCK_PROCEDIMENTO_CENTRALIZADO CHECK (centralizado IN ('S', 'N')),
    CONSTRAINT CHCK_PROCEDIMENTO_COMPRA_CONJUNTA CHECK (compra_conjunta IN ('S', 'N')),
    CONSTRAINT FK_PROCEDIMENTO_TB_TIPO_PROCEDIMENTO FOREIGN KEY (id_tipo_procedimento)
        REFERENCES TIPO_PROCEDIMENTO (id_tipo_procedimento)
);

CREATE TABLE IF NOT EXISTS CONTRATO (
    id_contrato         NUMBER(10),
    id_procedimento     NUMBER(10),
    objeto              VARCHAR2(4000),
    data_publicacao     DATE,
    data_celebracao     DATE,
    preco_contratual    NUMBER(15,2),
    prazo_execucao      NUMBER(10),
    ecologico           VARCHAR2(1),
    CONSTRAINT PK_CONTRATO PRIMARY KEY (id_contrato),
    CONSTRAINT CHCK_CONTRATO_ECOLOGICO CHECK (ecologico IN ('S', 'N')),
    CONSTRAINT FK_CONTRATO_TB_PROCEDIMENTO FOREIGN KEY (id_procedimento)
        REFERENCES PROCEDIMENTO (id_procedimento)
);

CREATE TABLE IF NOT EXISTS CONTRATO_TIPO_CONTRATO (
    id_contrato         NUMBER(10),
    id_tipo_contrato    NUMBER(10),
    CONSTRAINT PK_CONTRATO_TIPO_CONTRATO PRIMARY KEY (id_contrato, id_tipo_contrato),
    CONSTRAINT FK_CONTRATO_TIPO_CONTRATO_TB_CONTRATO FOREIGN KEY (id_contrato)
        REFERENCES CONTRATO (id_contrato),
    CONSTRAINT FK_CONTRATO_TIPO_CONTRATO_TB_TIPO_CONTRATO FOREIGN KEY (id_tipo_contrato)
        REFERENCES TIPO_CONTRATO (id_tipo_contrato)
);

CREATE TABLE IF NOT EXISTS CONTRATO_LOCAL_EXECUCAO (
    id_contrato         NUMBER(10),
    id_local_execucao   NUMBER(10),
    CONSTRAINT PK_CONTRATO_LOCAL_EXECUCAO PRIMARY KEY (id_contrato, id_local_execucao),
    CONSTRAINT FK_CONTRATO_LOCAL_EXECUCAO_TB_CONTRATO FOREIGN KEY (id_contrato)
        REFERENCES CONTRATO (id_contrato),
    CONSTRAINT FK_CONTRATO_LOCAL_EXECUCAO_TB_LOCAL_EXECUCAO FOREIGN KEY (id_local_execucao)
        REFERENCES LOCAL_EXECUCAO (id_local_execucao)
);

CREATE TABLE IF NOT EXISTS CONTRATO_CPV (
    id_contrato_cpv     NUMBER(10),
    id_contrato         NUMBER(10),
    codigo_cpv          VARCHAR2(10),
    valor               NUMBER(15,2),
    tipo_objeto         VARCHAR2(12),
    CONSTRAINT PK_CONTRATO_CPV PRIMARY KEY (id_contrato_cpv),
    CONSTRAINT CHCK_CONTRATO_CPV_TIPO_OBJETO CHECK (tipo_objeto IN ('PRINCIPAL', 'COMPLEMENTAR')),
    CONSTRAINT FK_CONTRATO_CPV_TB_CONTRATO FOREIGN KEY (id_contrato)
        REFERENCES CONTRATO (id_contrato),
    CONSTRAINT FK_CONTRATO_CPV_TB_CPV FOREIGN KEY (codigo_cpv)
        REFERENCES CPV (codigo_cpv)
);

CREATE TABLE IF NOT EXISTS CONTRATO_ENTIDADE (
    id_contrato     NUMBER(10),
    id_entidade     NUMBER(10),
    papel           VARCHAR2(13),
    CONSTRAINT PK_CONTRATO_ENTIDADE PRIMARY KEY (id_contrato, id_entidade, papel),
    CONSTRAINT CHCK_CONTRATO_ENTIDADE_PAPEL CHECK (papel IN ('ADJUDICANTE', 'ADJUDICATARIO')),
    CONSTRAINT FK_CONTRATO_ENTIDADE_TB_CONTRATO FOREIGN KEY (id_contrato)
        REFERENCES CONTRATO (id_contrato),
    CONSTRAINT FK_CONTRATO_ENTIDADE_TB_ENTIDADE FOREIGN KEY (id_entidade)
        REFERENCES ENTIDADE (id_entidade)
);


/* =====================================================================
   TP1 - CBD - Complementos de Bases de Dados, SEED
   ===================================================================== */

-- 1. PAIS
INSERT INTO PAIS (codigo_pais, designacao) VALUES ('PRT', 'Portugal');
INSERT INTO PAIS (codigo_pais, designacao) VALUES ('ESP', 'Espanha');
INSERT INTO PAIS (codigo_pais, designacao) VALUES ('FRA', 'França');
INSERT INTO PAIS (codigo_pais, designacao) VALUES ('DEU', 'Alemanha');
INSERT INTO PAIS (codigo_pais, designacao) VALUES ('ITA', 'Itália');

-- 2. NUTS
INSERT INTO NUTS (codigo_nuts, designacao) VALUES ('PT11', 'Norte');
INSERT INTO NUTS (codigo_nuts, designacao) VALUES ('PT16', 'Centro');
INSERT INTO NUTS (codigo_nuts, designacao) VALUES ('PT17', 'Área Metropolitana de Lisboa');
INSERT INTO NUTS (codigo_nuts, designacao) VALUES ('PT18', 'Alentejo');
INSERT INTO NUTS (codigo_nuts, designacao) VALUES ('PT15', 'Algarve');
INSERT INTO NUTS (codigo_nuts, designacao) VALUES ('PT20', 'Região Autónoma dos Açores');
INSERT INTO NUTS (codigo_nuts, designacao) VALUES ('PT30', 'Região Autónoma da Madeira');

-- 3. LOCAL_EXECUCAO
INSERT INTO LOCAL_EXECUCAO (id_local_execucao, descricao) VALUES (1, 'Covilhã - Zona industrial do Tortosendo');
INSERT INTO LOCAL_EXECUCAO (id_local_execucao, descricao) VALUES (2, 'Castelo Branco - Rede de abastecimento e saneamento');
INSERT INTO LOCAL_EXECUCAO (id_local_execucao, descricao) VALUES (3, 'Coimbra - Baixa e margem do Mondego');
INSERT INTO LOCAL_EXECUCAO (id_local_execucao, descricao) VALUES (4, 'Bragança - Eixos viários rurais');
INSERT INTO LOCAL_EXECUCAO (id_local_execucao, descricao) VALUES (5, 'Setúbal - Terminais e acessos rodoviários');
INSERT INTO LOCAL_EXECUCAO (id_local_execucao, descricao) VALUES (6, 'Funchal - Infraestruturas de drenagem');

-- 4. TIPO_CONTRATO
INSERT INTO TIPO_CONTRATO (id_tipo_contrato, designacao) VALUES (1, 'Empreitadas de obras públicas');
INSERT INTO TIPO_CONTRATO (id_tipo_contrato, designacao) VALUES (2, 'Locação ou aquisição de bens móveis');
INSERT INTO TIPO_CONTRATO (id_tipo_contrato, designacao) VALUES (3, 'Aquisição de serviços');
INSERT INTO TIPO_CONTRATO (id_tipo_contrato, designacao) VALUES (4, 'Concessão de obras públicas');

-- 5. CPV
INSERT INTO CPV (codigo_cpv, descricao) VALUES ('45233140', 'Obras rodoviárias');
INSERT INTO CPV (codigo_cpv, descricao) VALUES ('72263000', 'Serviços de implementação de software');
INSERT INTO CPV (codigo_cpv, descricao) VALUES ('09132100', 'Gasolina sem chumbo');
INSERT INTO CPV (codigo_cpv, descricao) VALUES ('71311000', 'Serviços de consultoria em engenharia civil');
INSERT INTO CPV (codigo_cpv, descricao) VALUES ('30213000', 'Computadores pessoais');
INSERT INTO CPV (codigo_cpv, descricao) VALUES ('90511000', 'Serviços de recolha de resíduos urbanos');

-- 6. TIPO_PROCEDIMENTO
INSERT INTO TIPO_PROCEDIMENTO (id_tipo_procedimento, designacao) VALUES (1, 'Ajuste direto');
INSERT INTO TIPO_PROCEDIMENTO (id_tipo_procedimento, designacao) VALUES (2, 'Concurso público');
INSERT INTO TIPO_PROCEDIMENTO (id_tipo_procedimento, designacao) VALUES (3, 'Concurso limitado por prévia qualificação');
INSERT INTO TIPO_PROCEDIMENTO (id_tipo_procedimento, designacao) VALUES (4, 'Consulta prévia');

-- 7. ENTIDADE
INSERT INTO ENTIDADE (id_entidade, identificador_fiscal, designacao, codigo_pais, codigo_nuts, pme)
VALUES (1, '600073148', 'Município da Covilhã', 'PRT', 'PT16', NULL);

INSERT INTO ENTIDADE (id_entidade, identificador_fiscal, designacao, codigo_pais, codigo_nuts, pme)
VALUES (2, '600075426', 'Câmara Municipal de Castelo Branco', 'PRT', 'PT16', NULL);

INSERT INTO ENTIDADE (id_entidade, identificador_fiscal, designacao, codigo_pais, codigo_nuts, pme)
VALUES (3, '600076899', 'Município de Coimbra', 'PRT', 'PT16', NULL);

INSERT INTO ENTIDADE (id_entidade, identificador_fiscal, designacao, codigo_pais, codigo_nuts, pme)
VALUES (4, '600077917', 'Município de Bragança', 'PRT', 'PT11', NULL);

INSERT INTO ENTIDADE (id_entidade, identificador_fiscal, designacao, codigo_pais, codigo_nuts, pme)
VALUES (5, '506194820', 'Beira Alta Construções e Terraplenagens, Lda.', 'PRT', 'PT16', 'S');

INSERT INTO ENTIDADE (id_entidade, identificador_fiscal, designacao, codigo_pais, codigo_nuts, pme)
VALUES (6, '508924115', 'Mondego & Zêzere Projetos Hidráulicos, S.A.', 'PRT', 'PT16', 'S');

INSERT INTO ENTIDADE (id_entidade, identificador_fiscal, designacao, codigo_pais, codigo_nuts, pme)
VALUES (7, '511462803', 'Transmontana de Pavimentos e Betuminosos, Lda.', 'PRT', 'PT11', 'N');

INSERT INTO ENTIDADE (id_entidade, identificador_fiscal, designacao, codigo_pais, codigo_nuts, pme)
VALUES (8, '509184732', 'Sado & Tejo Soluções Informáticas, Lda.', 'PRT', 'PT17', 'S');

INSERT INTO ENTIDADE (id_entidade, identificador_fiscal, designacao, codigo_pais, codigo_nuts, pme)
VALUES (9, '513902641', 'Atlântica de Obras Subaquáticas, Unipessoal Lda.', 'PRT', 'PT30', 'S');

INSERT INTO ENTIDADE (id_entidade, identificador_fiscal, designacao, codigo_pais, codigo_nuts, pme)
VALUES (10, NULL, 'Estudio Técnico del Duero y Tajo', 'ESP', NULL, NULL);

-- 8. PROCEDIMENTO
INSERT INTO PROCEDIMENTO (id_procedimento, id_tipo_procedimento, centralizado, compra_conjunta)
VALUES (201, 2, 'N', 'N');

INSERT INTO PROCEDIMENTO (id_procedimento, id_tipo_procedimento, centralizado, compra_conjunta)
VALUES (202, 4, 'N', 'S');

INSERT INTO PROCEDIMENTO (id_procedimento, id_tipo_procedimento, centralizado, compra_conjunta)
VALUES (203, 2, 'S', 'N');

INSERT INTO PROCEDIMENTO (id_procedimento, id_tipo_procedimento, centralizado, compra_conjunta)
VALUES (204, 1, 'N', 'N');

INSERT INTO PROCEDIMENTO (id_procedimento, id_tipo_procedimento, centralizado, compra_conjunta)
VALUES (205, 3, 'N', 'S');

-- 9. CONTRATO
INSERT INTO CONTRATO (id_contrato, id_procedimento, objeto, data_publicacao, data_celebracao, preco_contratual, prazo_execucao, ecologico)
VALUES (2001, 201, 'Alargamento de arruamentos e drenagem pluvial no Tortosendo', DATE '2026-01-12', DATE '2026-01-29', 312450.00, 180, 'N');

INSERT INTO CONTRATO (id_contrato, id_procedimento, objeto, data_publicacao, data_celebracao, preco_contratual, prazo_execucao, ecologico)
VALUES (2002, 202, 'Elaboração de projeto de reforço de condutas adutoras', DATE '2026-02-05', DATE '2026-02-19', 54800.00, 90, 'S');

INSERT INTO CONTRATO (id_contrato, id_procedimento, objeto, data_publicacao, data_celebracao, preco_contratual, prazo_execucao, ecologico)
VALUES (2003, 203, 'Fornecimento de postos de trabalho informáticos e licenciamento', DATE '2026-03-02', DATE '2026-03-16', 88600.00, 60, 'S');

INSERT INTO CONTRATO (id_contrato, id_procedimento, objeto, data_publicacao, data_celebracao, preco_contratual, prazo_execucao, ecologico)
VALUES (2004, 204, 'Conservação corrente de caminhos vicinais e bermas', DATE '2026-03-25', DATE '2026-04-03', 142900.75, 210, 'N');

INSERT INTO CONTRATO (id_contrato, id_procedimento, objeto, data_publicacao, data_celebracao, preco_contratual, prazo_execucao, ecologico)
VALUES (2005, 205, 'Reabilitação de coletores de águas residuais e estações elevatórias', DATE '2026-04-14', DATE '2026-05-04', 615000.00, 270, 'S');

-- 10. CONTRATO_TIPO_CONTRATO
INSERT INTO CONTRATO_TIPO_CONTRATO (id_contrato, id_tipo_contrato) VALUES (2001, 1);
INSERT INTO CONTRATO_TIPO_CONTRATO (id_contrato, id_tipo_contrato) VALUES (2002, 3);
INSERT INTO CONTRATO_TIPO_CONTRATO (id_contrato, id_tipo_contrato) VALUES (2003, 2);
INSERT INTO CONTRATO_TIPO_CONTRATO (id_contrato, id_tipo_contrato) VALUES (2003, 3);
INSERT INTO CONTRATO_TIPO_CONTRATO (id_contrato, id_tipo_contrato) VALUES (2004, 1);
INSERT INTO CONTRATO_TIPO_CONTRATO (id_contrato, id_tipo_contrato) VALUES (2005, 1);

-- 11. CONTRATO_LOCAL_EXECUCAO
INSERT INTO CONTRATO_LOCAL_EXECUCAO (id_contrato, id_local_execucao) VALUES (2001, 1);
INSERT INTO CONTRATO_LOCAL_EXECUCAO (id_contrato, id_local_execucao) VALUES (2002, 2);
INSERT INTO CONTRATO_LOCAL_EXECUCAO (id_contrato, id_local_execucao) VALUES (2003, 3);
INSERT INTO CONTRATO_LOCAL_EXECUCAO (id_contrato, id_local_execucao) VALUES (2004, 4);
INSERT INTO CONTRATO_LOCAL_EXECUCAO (id_contrato, id_local_execucao) VALUES (2005, 5);
INSERT INTO CONTRATO_LOCAL_EXECUCAO (id_contrato, id_local_execucao) VALUES (2005, 6);

-- 12. CONTRATO_CPV
INSERT INTO CONTRATO_CPV (id_contrato_cpv, id_contrato, codigo_cpv, valor, tipo_objeto)
VALUES (101, 2001, '45233140', 312450.00, 'PRINCIPAL');

INSERT INTO CONTRATO_CPV (id_contrato_cpv, id_contrato, codigo_cpv, valor, tipo_objeto)
VALUES (102, 2002, '71311000', 54800.00, 'PRINCIPAL');

INSERT INTO CONTRATO_CPV (id_contrato_cpv, id_contrato, codigo_cpv, valor, tipo_objeto)
VALUES (103, 2003, '30213000', 63600.00, 'PRINCIPAL');

INSERT INTO CONTRATO_CPV (id_contrato_cpv, id_contrato, codigo_cpv, valor, tipo_objeto)
VALUES (104, 2003, '72263000', 25000.00, 'COMPLEMENTAR');

INSERT INTO CONTRATO_CPV (id_contrato_cpv, id_contrato, codigo_cpv, valor, tipo_objeto)
VALUES (105, 2004, '45233140', 142900.75, 'PRINCIPAL');

INSERT INTO CONTRATO_CPV (id_contrato_cpv, id_contrato, codigo_cpv, valor, tipo_objeto)
VALUES (106, 2005, '90511000', 615000.00, 'PRINCIPAL');

-- 13. CONTRATO_ENTIDADE
INSERT INTO CONTRATO_ENTIDADE (id_contrato, id_entidade, papel) VALUES (2001, 1, 'ADJUDICANTE');
INSERT INTO CONTRATO_ENTIDADE (id_contrato, id_entidade, papel) VALUES (2001, 5, 'ADJUDICATARIO');

INSERT INTO CONTRATO_ENTIDADE (id_contrato, id_entidade, papel) VALUES (2002, 2, 'ADJUDICANTE');
INSERT INTO CONTRATO_ENTIDADE (id_contrato, id_entidade, papel) VALUES (2002, 6, 'ADJUDICATARIO');

INSERT INTO CONTRATO_ENTIDADE (id_contrato, id_entidade, papel) VALUES (2003, 3, 'ADJUDICANTE');
INSERT INTO CONTRATO_ENTIDADE (id_contrato, id_entidade, papel) VALUES (2003, 8, 'ADJUDICATARIO');

INSERT INTO CONTRATO_ENTIDADE (id_contrato, id_entidade, papel) VALUES (2004, 4, 'ADJUDICANTE');
INSERT INTO CONTRATO_ENTIDADE (id_contrato, id_entidade, papel) VALUES (2004, 7, 'ADJUDICATARIO');

INSERT INTO CONTRATO_ENTIDADE (id_contrato, id_entidade, papel) VALUES (2005, 2, 'ADJUDICANTE');
INSERT INTO CONTRATO_ENTIDADE (id_contrato, id_entidade, papel) VALUES (2005, 9, 'ADJUDICATARIO');

COMMIT;


/* =====================================================================
   TP1 - CBD - Complementos de Bases de Dados, ENUNCIADO
   ===================================================================== */

--1. a)

create or replace PROCEDURE Resumo_Entidade (
    p_parte_nome IN Entidade.designacao%TYPE
) IS
    v_encontrou BOOLEAN := FALSE;

    CURSOR c_entidades IS
        WITH contratos_por_papel AS (
            SELECT DISTINCT
                ce.id_entidade,
                ce.id_contrato,
                TRIM(UPPER(ce.papel)) AS papel_norm,
                c.preco_contratual
            FROM
                Contrato_Entidade ce
                JOIN Contrato c
                    ON c.id_contrato = ce.id_contrato
            WHERE
                TRIM(UPPER(ce.papel)) IN ('ADJUDICANTE', 'ADJUDICATARIO')
        )
        SELECT
            e.id_entidade,
            e.designacao,
            e.identificador_fiscal,
            COUNT(DISTINCT ce.id_contrato) AS total_contratos,
            COUNT(
                DISTINCT CASE
                    WHEN cpp.papel_norm = 'ADJUDICANTE' THEN cpp.id_contrato
                END
            ) AS total_adjudicante,
            NVL(
                SUM(
                    CASE
                        WHEN cpp.papel_norm = 'ADJUDICANTE' THEN cpp.preco_contratual
                    END
                ),
                0
            ) AS valor_total_adjudicante,
            COUNT(
                DISTINCT CASE
                    WHEN cpp.papel_norm = 'ADJUDICATARIO' THEN cpp.id_contrato
                END
            ) AS total_adjudicatario,
            NVL(
                SUM(
                    CASE
                        WHEN cpp.papel_norm = 'ADJUDICATARIO' THEN cpp.preco_contratual
                    END
                ),
                0
            ) AS valor_total_adjudicatario
        FROM
            Entidade e
            LEFT JOIN Contrato_Entidade ce
                ON ce.id_entidade = e.id_entidade
            LEFT JOIN contratos_por_papel cpp
                ON cpp.id_entidade = e.id_entidade
        WHERE
            p_parte_nome IS NOT NULL
            AND INSTR(UPPER(e.designacao), UPPER(p_parte_nome)) > 0
        GROUP BY
            e.id_entidade,
            e.designacao,
            e.identificador_fiscal
        ORDER BY
            e.id_entidade;
BEGIN
    FOR r IN c_entidades LOOP
        v_encontrou := TRUE;
        DBMS_OUTPUT.PUT_LINE(
            'ID: ' || r.id_entidade ||
            ' | Designação: ' || r.designacao ||
            ' | NIF/Identificador Fiscal: ' || r.identificador_fiscal ||
            ' | Contratos distintos: ' || r.total_contratos ||
            ' | Adjudicante: ' || r.total_adjudicante ||
            ' (' || r.valor_total_adjudicante || ' €)' ||
            ' | Adjudicatário: ' || r.total_adjudicatario ||
            ' (' || r.valor_total_adjudicatario || ' €)'
        );
    END LOOP;

    IF NOT v_encontrou THEN
        DBMS_OUTPUT.PUT_LINE(
            'Não foram encontradas entidades com "' || NVL(p_parte_nome, '') || '" na designação.'
        );
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ocorreu um erro ao pesquisar entidades: ' || SQLERRM);
        RAISE;

END Resumo_Entidade;


--Testar Procedure Resumo_Entidade
SET SERVEROUTPUT ON;

BEGIN
    Resumo_Entidade('Castelo Branco');
END;

/*=================================================*/
--1. b)
CREATE TABLE IF NOT EXISTS RESULTADO_LOCALIZACAO (
    id_contrato         NUMBER(10),
    objeto              VARCHAR2(4000),
    pais                VARCHAR2(100),
    distrito            VARCHAR2(100),
    concelho            VARCHAR2(100),
    preco_contratual    DECIMAL(15,2)
);

CREATE OR REPLACE FUNCTION Procura_Contratos_Concelho (
    p_distrito IN VARCHAR2,
    p_concelho IN VARCHAR2
) RETURN NUMBER
IS
    v_linhas_inseridas NUMBER := 0;
BEGIN

    DELETE FROM RESULTADO_LOCALIZACAO;

    INSERT INTO RESULTADO_LOCALIZACAO (
        id_contrato,
        objeto,
        pais,
        distrito,
        concelho,
        preco_contratual
    )
    SELECT DISTINCT
        c.id_contrato,
        c.objeto,
        'Portugal' AS pais,
        p_distrito AS distrito,

        TRIM(
            REGEXP_SUBSTR(
                le.descricao,
                '([^-]+)',
                1,
                1,
                NULL,
                1
            )
        ) AS concelho,

        c.preco_contratual

    FROM CONTRATO c
    JOIN CONTRATO_LOCAL_EXECUCAO cle
        ON cle.id_contrato = c.id_contrato
    JOIN LOCAL_EXECUCAO le
        ON le.id_local_execucao = cle.id_local_execucao

    WHERE LOWER(
        TRIM(
            REGEXP_SUBSTR(
                le.descricao,
                '([^-]+)',
                1,
                1,
                NULL,
                1
            )
        )
    ) = LOWER(TRIM(p_concelho));

    v_linhas_inseridas := SQL%ROWCOUNT;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE(
        'Linhas inseridas: ' || v_linhas_inseridas
    );

    IF v_linhas_inseridas > 0 THEN
        RETURN 0;
    ELSE
        RETURN 1;
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('ERRO: ' || SQLERRM);
        ROLLBACK;
        RETURN 1;
END;


-- TESTE FUNC Procura_Contratos_Concelho
DECLARE
    v_res NUMBER;
BEGIN
    v_res := Procura_Contratos_Concelho('Castelo Branco', 'Covilhã');
    DBMS_OUTPUT.PUT_LINE('Retorno: ' || v_res);
END;

SELECT * FROM RESULTADO_LOCALIZACAO;


/*===========================================*/
--2. a)

CREATE OR REPLACE TRIGGER ActualizaTotalContratos
AFTER INSERT OR DELETE OR UPDATE OF id_procedimento ON CONTRATO
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        UPDATE PROCEDIMENTO p
        SET p.total_contratos = NVL(p.total_contratos, 0) + 1
        WHERE p.id_procedimento = :NEW.id_procedimento;

    ELSIF DELETING THEN
        UPDATE PROCEDIMENTO p
        SET p.total_contratos = NVL(p.total_contratos, 0) - 1
        WHERE p.id_procedimento = :OLD.id_procedimento;

    ELSIF UPDATING('ID_PROCEDIMENTO') THEN
        IF (:OLD.id_procedimento IS NULL AND :NEW.id_procedimento IS NOT NULL)
           OR (:OLD.id_procedimento IS NOT NULL AND :NEW.id_procedimento IS NULL)
           OR (:OLD.id_procedimento <> :NEW.id_procedimento) THEN

            IF :OLD.id_procedimento IS NOT NULL THEN
                UPDATE PROCEDIMENTO p
                SET p.total_contratos = NVL(p.total_contratos, 0) - 1
                WHERE p.id_procedimento = :OLD.id_procedimento;
            END IF;

            IF :NEW.id_procedimento IS NOT NULL THEN
                UPDATE PROCEDIMENTO p
                SET p.total_contratos = NVL(p.total_contratos, 0) + 1
                WHERE p.id_procedimento = :NEW.id_procedimento;
            END IF;
        END IF;
    END IF;
END ActualizaTotalContratos;
/

--Testar Trigger AtualizatotalContratos
SET SERVEROUTPUT ON;

DECLARE
    v_col NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_col
    FROM user_tab_columns
    WHERE table_name = 'PROCEDIMENTO'
      AND column_name = 'TOTAL_CONTRATOS';

    IF v_col = 0 THEN
        EXECUTE IMMEDIATE 'ALTER TABLE PROCEDIMENTO ADD (total_contratos NUMBER(10) DEFAULT 0)';
    END IF;
END;
/

UPDATE PROCEDIMENTO p
SET total_contratos = (
    SELECT COUNT(*)
    FROM CONTRATO c
    WHERE c.id_procedimento = p.id_procedimento
);

-- =====================================================================
-- 1. PREPARAÇÃO: 2 procedimentos de teste (com 0 contratos iniciais)
-- =====================================================================
INSERT INTO PROCEDIMENTO (id_procedimento, id_tipo_procedimento, centralizado, compra_conjunta, total_contratos)
SELECT 990001, MIN(id_tipo_procedimento), 'N', 'N', 0
FROM TIPO_PROCEDIMENTO;

INSERT INTO PROCEDIMENTO (id_procedimento, id_tipo_procedimento, centralizado, compra_conjunta, total_contratos)
SELECT 990002, MIN(id_tipo_procedimento), 'N', 'N', 0
FROM TIPO_PROCEDIMENTO;

PROMPT === Estado inicial (esperado: 990001 = 0, 990002 = 0) ===
SELECT id_procedimento, total_contratos
FROM PROCEDIMENTO
WHERE id_procedimento IN (990001, 990002)
ORDER BY id_procedimento;

-- =====================================================================
-- 2. TESTE INSERT: inserir 2 contratos em 990001
-- =====================================================================
INSERT INTO CONTRATO (id_contrato, id_procedimento, objeto, preco_contratual, ecologico)
VALUES (9900001, 990001, 'Teste INSERT 1', 1000.00, 'N');

INSERT INTO CONTRATO (id_contrato, id_procedimento, objeto, preco_contratual, ecologico)
VALUES (9900002, 990001, 'Teste INSERT 2', 2000.00, 'S');


PROMPT === Após INSERT de 2 contratos em 990001 (re: 990001 = 2, 990002 = 0) ===
SELECT id_procedimento, total_contratos
FROM PROCEDIMENTO
WHERE id_procedimento IN (990001, 990002)
ORDER BY id_procedimento;

-- =====================================================================
-- 3. TESTE UPDATE (mesmo id_procedimento): alterar outro campo sem mudar id_procedimento
-- =====================================================================
UPDATE CONTRATO
SET preco_contratual = 1250.00,
    id_procedimento = 990001
WHERE id_contrato = 9900001;

PROMPT === Após UPDATE sem alterar id_procedimento (re: 990001 = 2, 990002 = 0) ===
SELECT id_procedimento, total_contratos
FROM PROCEDIMENTO
WHERE id_procedimento IN (990001, 990002)
ORDER BY id_procedimento;

-- =====================================================================
-- 4. TESTE UPDATE (mudança de id_procedimento): mover 9900002 de 990001 para 990002
-- =====================================================================
UPDATE CONTRATO
SET id_procedimento = 990002
WHERE id_contrato = 9900002;

PROMPT === Após UPDATE movendo contrato de 990001 para 990002 (re: 990001 = 1, 990002 = 1) ===
SELECT id_procedimento, total_contratos
FROM PROCEDIMENTO
WHERE id_procedimento IN (990001, 990002)
ORDER BY id_procedimento;

-- =====================================================================
-- 5. TESTE DELETE: apagar contrato 9900001 de 990001
-- =====================================================================
DELETE FROM CONTRATO
WHERE id_contrato = 9900001;

PROMPT === Após DELETE de contrato em 990001 (re: 990001 = 0, 990002 = 1) ===
SELECT id_procedimento, total_contratos
FROM PROCEDIMENTO
WHERE id_procedimento IN (990001, 990002)
ORDER BY id_procedimento;

-- Reverter tudo para deixar a base de dados limpa
ROLLBACK;


/*=======================================*/
--2. b)

CREATE TABLE REGISTA_ALTERACOES_PRECOS (
    id_alteracao   NUMBER GENERATED BY DEFAULT AS IDENTITY,
    id_contrato    NUMBER NOT NULL,
    objeto         VARCHAR2(500),
    preco_antigo   NUMBER(12, 2),
    novo_preco     NUMBER(12, 2),
    data_alteracao DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT PK_REGISTA_ALTERACOES_PRECOS PRIMARY KEY (id_alteracao)
);

create or replace trigger AuditaPrecosContratos
after update of preco_contratual or delete on Contrato
for each row
begin
  if updating('preco_contratual') then
    if nvl(:old.preco_contratual, -1) <> nvl(:new.preco_contratual, -1) then
      INSERT INTO REGISTA_ALTERACOES_PRECOS (
          id_contrato,
          objeto,
          preco_antigo,
          novo_preco,
          data_alteracao
      ) VALUES (
          :OLD.id_contrato,
          :OLD.objeto,
          :OLD.preco_contratual,
          :NEW.preco_contratual,
          SYSDATE
      );
    end if;

    elsif deleting then
      INSERT INTO REGISTA_ALTERACOES_PRECOS (
          id_contrato,
          objeto,
          preco_antigo,
          novo_preco,
          data_alteracao
      ) VALUES (
          :OLD.id_contrato,
          :OLD.objeto,
          :OLD.preco_contratual,
          NULL,
          SYSDATE
      );
  end if;
end AuditaPrecosContratos;

--Testes trigger AuditaPrecosContratos
SET SERVEROUTPUT ON;

-- =========================================================================
-- PREPARAÇÃO: limpar eventuais dados de teste anteriores
-- =========================================================================
DELETE FROM REGISTA_ALTERACOES_PRECOS WHERE id_contrato = 99902;
DELETE FROM Contrato WHERE id_contrato = 99902;

-- Inserir contrato de teste usando um id_procedimento existente em Procedimento
INSERT INTO Contrato (id_contrato, id_procedimento, objeto, preco_contratual)
VALUES (99902, 201, 'Objeto inicial', 5000.00);

-- Confirmar que o INSERT não cria registo de auditoria
SELECT COUNT(*) AS registos_apos_insert
FROM REGISTA_ALTERACOES_PRECOS
WHERE id_contrato = 99902;

-- =========================================================================
-- TESTE 1: UPDATE sem alterar preco_contratual (não deve auditar)
-- =========================================================================
UPDATE Contrato
SET objeto = 'Objeto alterado sem mudar preco',
    preco_contratual = 5000.00
WHERE id_contrato = 99902;

-- Esperado: 0 linhas para id_contrato = 99902
SELECT id_alteracao, id_contrato, objeto, preco_antigo, novo_preco, data_alteracao
FROM REGISTA_ALTERACOES_PRECOS
WHERE id_contrato = 99902
ORDER BY id_alteracao;

-- =========================================================================
-- TESTE 2: UPDATE alterando preco_contratual (deve registar valores anteriores e novo)
-- =========================================================================
UPDATE Contrato
SET objeto = 'Objeto apos alteracao de preco',
    preco_contratual = 6250.00
WHERE id_contrato = 99902;

-- Esperado: 1 linha com objeto='Objeto alterado sem mudar preco', preco_antigo=5000.00, novo_preco=6250.00
SELECT id_alteracao, id_contrato, objeto, preco_antigo, novo_preco, data_alteracao
FROM REGISTA_ALTERACOES_PRECOS
WHERE id_contrato = 99902
ORDER BY id_alteracao;

-- =========================================================================
-- TESTE 3: DELETE do contrato (deve registar valores anteriores com novo_preco = NULL)
-- =========================================================================
DELETE FROM Contrato
WHERE id_contrato = 99902;

-- Esperado: 2.ª linha com objeto='Objeto apos alteracao de preco', preco_antigo=6250.00, novo_preco=NULL
SELECT id_alteracao, id_contrato, objeto, preco_antigo, novo_preco, data_alteracao
FROM REGISTA_ALTERACOES_PRECOS
WHERE id_contrato = 99902
ORDER BY id_alteracao;

-- =========================================================================
-- LIMPEZA FINAL (opcional)
-- =========================================================================
DELETE FROM REGISTA_ALTERACOES_PRECOS WHERE id_contrato = 99902;


/*==========================================*/
--3. a)

/*
    Crie uma função Total_Contratos_Entidade_Papel, em PL/SQL, 
    que receba o identificador de uma entidade (p_id_entidade) e 
    um papel (p_papel, por exemplo, adjudicante ou adjudicatário) e 
    devolva o número total de registos associados a essa entidade com 
    esse papel na tabela CONTRATO_ENTIDADE (ignorando diferenças entre 
    maiúsculas e minúsculas na comparação do papel).

    A função deve devolver 0 caso não existam dados (NO_DATA_FOUND) e 
    -1 caso ocorra qualquer outro erro (OTHERS). Caso entenda necessário 
    criar estruturas de apoio adicionais (como a tabela ALERTA_CONTRATO), 
    deve incluí-las no script de resolução sem alterar as condições 
    iniciais propostas.
*/

create table IF NOT EXISTS ALERTA_CONTRATO (
    id_contrato     number,
    preco_anterior  number(12, 2),
    preco_novo      number(12, 2),
    mensagem        varchar2(200),
    data_registo    date
);

create or replace function Total_Contratos_Entidade_Papel(
  p_id_entidade in Entidade.id_entidade%type,
  p_papel in Contrato_Entidade.papel%type
) return number
is
  v_total number := 0;
begin
  select count(*)
  into v_total
  from Contrato_Entidade
  where id_entidade = p_id_entidade and lower(papel) = lower(p_papel);

  return v_total;

  exception
    when no_data_found then
      return 0;
    when others then
      return -1;
end Total_Contratos_Entidade_Papel;

--3. b)

/*
    Considere a tabela de apoio ALERTA_CONTRATO (
            id_contrato, 
            preco_anterior, 
            preco_novo, 
            mensagem, 
            data_registo
    )

    Crie um trigger Verifica_Preco_Contrato, em PL/SQL, 
    que seja disparado após a atualização do atributo 
    preco_contratual na tabela CONTRATO, validando cada 
    registo afetado de acordo com as seguintes regras:

        Redução de preço: caso o novo preço contratual seja 
        inferior ao anterior, deverá registar um alerta na 
        tabela ALERTA_CONTRATO com a mensagem 
        'Redução de preço contratual';

        Aumento excessivo: caso o novo preço contratual seja 
        superior ao dobro do preço anterior, deverá registar 
        um alerta na tabela ALERTA_CONTRATO com a mensagem 
        'Aumento superior ao dobro do preço anterior'.
*/

create or replace trigger Verifica_Preco_Contrato
after update of preco_contratual on Contrato
for each row
declare
  v_msg ALERTA_CONTRATO.mensagem%type;
begin
  if :new.preco_contratual < :old.preco_contratual then
    v_msg := 'Redução de preço contratual';
    dbms_output.put_line('Contrato ' || :old.id_contrato || ': ' || v_msg);

    insert into ALERTA_CONTRATO (
      id_contrato,
      preco_anterior,
      preco_novo,
      mensagem,
      data_registo
    ) values (
      :old.id_contrato,
      :old.preco_contratual,
      :new.preco_contratual,
      v_msg,
      sysdate
    );
  
  elsif :new.preco_contratual > :old.preco_contratual * 2 then
    v_msg := 'Aumento superior ao dobro do preço anterior';
    dbms_output.put_line('Contrato ' || :old.id_contrato || ': ' || v_msg);

    insert into ALERTA_CONTRATO (
      id_contrato,
      preco_anterior,
      preco_novo,
      mensagem,
      data_registo
    ) values (
      :old.id_contrato,
      :old.preco_contratual,
      :new.preco_contratual,
      v_msg,
      sysdate
    );
  end if;

  exception
    when others then
      dbms_output.put_line('Erro no trigger: ' || sqlerrm);
end Verifica_Preco_Contrato;


--3. a) --> TESTES
SET SERVEROUTPUT ON;

-- 1. Descobrir um id_entidade válido que exista na tabela Contrato_Entidade
SELECT id_entidade, papel, COUNT(*) AS total
FROM Contrato_Entidade
GROUP BY id_entidade, papel
FETCH FIRST 5 ROWS ONLY;

-- 2. Testar a função numa consulta SQL
SELECT
    id_entidade,
    designacao,
    Total_Contratos_Entidade_Papel(id_entidade, 'Adjudicante')   AS total_adjudicante,
    Total_Contratos_Entidade_Papel(id_entidade, 'Adjudicatario') AS total_adjudicatario
FROM Entidade
WHERE id_entidade = 1;

-- 3. Testar a função com diferenças entre maiúsculas e minúsculas (ex.: 'adjudicante')
SELECT Total_Contratos_Entidade_Papel(1, 'adjudicante') AS teste_minusculas
FROM DUAL;

-- 4. Testar dentro de um bloco PL/SQL anónimo (incluindo uma entidade inexistente)
DECLARE
    v_total_adj  NUMBER;
    v_total_inex NUMBER;
BEGIN
    v_total_adj := Total_Contratos_Entidade_Papel(1, 'Adjudicante');
    DBMS_OUTPUT.PUT_LINE('Total como Adjudicante: ' || v_total_adj);

    v_total_inex := Total_Contratos_Entidade_Papel(-99999, 'Adjudicante');
    DBMS_OUTPUT.PUT_LINE('Total para entidade inexistente: ' || v_total_inex);
END;


--3. b) --> TESTES

-- 1. Descobrir um id_procedimento válido para poder inserir um contrato de teste
SELECT id_procedimento
FROM Procedimento
FETCH FIRST 1 ROW ONLY;

-- 2. Preparação: limpar dados de teste anteriores e inserir contrato com preço 1000.00
DELETE FROM ALERTA_CONTRATO WHERE id_contrato = 99903;
DELETE FROM Contrato WHERE id_contrato = 99903;

INSERT INTO Contrato (id_contrato, id_procedimento, objeto, preco_contratual)
VALUES (99903, 201, 'Contrato teste trigger 3b', 1000.00);

-- Confirmar que não existem alertas iniciais (0 linhas)
SELECT * FROM ALERTA_CONTRATO WHERE id_contrato = 99903;

-- 3. TESTE 1: Aumento moderado (de 1000.00 para 1500.00 — não ultrapassa o dobro)
--    RE: não dispara alerta (0 linhas em ALERTA_CONTRATO)
UPDATE Contrato
SET preco_contratual = 1500.00
WHERE id_contrato = 99903;

SELECT * FROM ALERTA_CONTRATO WHERE id_contrato = 99903;

-- 4. TESTE 2: Aumento superior ao dobro (de 1500.00 para 3500.00)
--    RE: 1 registo em ALERTA_CONTRATO com 'Aumento superior ao dobro do preco anterior'
UPDATE Contrato
SET preco_contratual = 3500.00
WHERE id_contrato = 99903;

SELECT id_contrato, preco_anterior, preco_novo, mensagem, data_registo
FROM ALERTA_CONTRATO
WHERE id_contrato = 99903;

-- 5. TESTE 3: Redução do preço contratual (de 3500.00 para 2000.00)
--    RE: 2.º registo em ALERTA_CONTRATO com 'Reducao de preco contratual'
UPDATE Contrato
SET preco_contratual = 2000.00
WHERE id_contrato = 99903;

SELECT id_contrato, preco_anterior, preco_novo, mensagem, data_registo
FROM ALERTA_CONTRATO
WHERE id_contrato = 99903;

-- 6. Limpeza final dos registos de teste
DELETE FROM ALERTA_CONTRATO WHERE id_contrato = 99903;
DELETE FROM Contrato WHERE id_contrato = 99903;

rollback;



/* =====================================================================
   TP1 - CBD - Complementos de Bases de Dados, LIMPEZA (DELETE)
   ===================================================================== */
   
DROP TABLE IF EXISTS CONTRATO_ENTIDADE;
DROP TABLE IF EXISTS CONTRATO_CPV;
DROP TABLE IF EXISTS CONTRATO_LOCAL_EXECUCAO;
DROP TABLE IF EXISTS CONTRATO_TIPO_CONTRATO;
DROP TABLE IF EXISTS CONTRATO;
DROP TABLE IF EXISTS PROCEDIMENTO;
DROP TABLE IF EXISTS ENTIDADE;
DROP TABLE IF EXISTS TIPO_PROCEDIMENTO;
DROP TABLE IF EXISTS CPV;
DROP TABLE IF EXISTS TIPO_CONTRATO;
DROP TABLE IF EXISTS LOCAL_EXECUCAO;
DROP TABLE IF EXISTS PAIS;
DROP TABLE IF EXISTS NUTS;

-- 1. Tabelas associativas / dependentes de CONTRATO
DELETE FROM CONTRATO_ENTIDADE;
DELETE FROM CONTRATO_CPV;
DELETE FROM CONTRATO_LOCAL_EXECUCAO;
DELETE FROM CONTRATO_TIPO_CONTRATO;

-- 2. Tabelas principais com chaves estrangeiras
DELETE FROM CONTRATO;
DELETE FROM PROCEDIMENTO;
DELETE FROM ENTIDADE;

-- 3. Tabelas de domínio / lookup
DELETE FROM TIPO_PROCEDIMENTO;
DELETE FROM CPV;
DELETE FROM TIPO_CONTRATO;
DELETE FROM LOCAL_EXECUCAO;
DELETE FROM NUTS;
DELETE FROM PAIS;

-- Opcional: limpar também a tabela de resultados do exercício
DELETE FROM RESULTADO_LOCALIZACAO;

COMMIT;