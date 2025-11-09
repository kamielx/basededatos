BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE propiedad CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE empleado CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE cliente CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
-- ==========================================================
CREATE TABLE cliente (
    rut_cliente       VARCHAR2(20)   PRIMARY KEY,
    nombre            VARCHAR2(100)  NOT NULL,
    apellido_paterno  VARCHAR2(100)  NOT NULL,
    apellido_materno  VARCHAR2(100),
    celular           VARCHAR2(20),
    direccion         VARCHAR2(200),
    renta             NUMBER(12,2)
);

CREATE TABLE empleado (
    rut_empleado     VARCHAR2(20)   PRIMARY KEY,
    nombre           VARCHAR2(100)  NOT NULL,
    apellido_paterno VARCHAR2(100)  NOT NULL,
    apellido_materno VARCHAR2(100),
    cod_categoria    NUMBER(2)      NOT NULL,
    cod_sucursal     NUMBER(2)      NOT NULL,
    sueldo           NUMBER(12,2)   NOT NULL
);

CREATE TABLE propiedad (
    id_propiedad     NUMBER(10)     PRIMARY KEY,
    tipo_propiedad   CHAR(1)        NOT NULL,
    valor_arriendo   NUMBER(12,2)   NOT NULL,
    superficie       NUMBER(10,2)   NOT NULL,
    direccion        VARCHAR2(200)
);

-- ==========================================================
-- Datos de prueba
-- ==========================================================
INSERT INTO cliente VALUES ('12.345.678-9','MARIA','ROJAS','DIAZ','987654321','AV. LAS CONDES 1000',650000);
INSERT INTO cliente VALUES ('14.567.890-1','CARLOS','PEREZ','SOTO','912345678','SANTA ISABEL 456',420000);
INSERT INTO cliente VALUES ('15.111.222-3','ANA','LOPEZ','CASTRO','987111222','BULNES 210',195000);
INSERT INTO cliente VALUES ('16.222.333-4','JOSE','GONZALEZ','RAMIREZ','978222333','GRAN AVENIDA 789',510000);
INSERT INTO cliente VALUES ('17.333.444-5','SOFIA','HERRERA','ALVAREZ',NULL,'METROPOLITANO 55',380000);

-- Empleados (datos de ejemplo)
INSERT INTO empleado VALUES ('11.111.111-1','JUAN','TORO','SALAS',1,10,2200000);
INSERT INTO empleado VALUES ('22.222.222-2','MARIO','CASTRO','REYES',2,20,1450000);
INSERT INTO empleado VALUES ('33.333.333-3','ANDREA','PEREZ','VEGA',3,30,980000);
INSERT INTO empleado VALUES ('44.444.444-4','MARTA','DIAZ','NUÑEZ',4,40,700000);
INSERT INTO empleado VALUES ('55.555.555-5','PEDRO','CAMPOS','SALAZAR',3,10,1100000);

-- Propiedades (datos de ejemplo)
INSERT INTO propiedad VALUES (1,'A',550000,120,'AV. LAS CONDES 123');
INSERT INTO propiedad VALUES (2,'B',420000,80,'SANTA ISABEL 456');
INSERT INTO propiedad VALUES (3,'C',900000,150,'GRAN AVENIDA 789');
INSERT INTO propiedad VALUES (4,'D',750000,250,'CAMINO A MELIPILLA 1200');
INSERT INTO propiedad VALUES (5,'E',1500000,200,'SAN JOSE DE MAIPO 45');

COMMIT;

-- ==========================================================
-- Listado de Clientes con Rango de Renta
-- ==========================================================

SELECT
    REGEXP_REPLACE(c.rut_cliente, '^([0-9]{1,2})([0-9]{3})([0-9]{3})([-0-9Kk])$', '\1.\2.\3-\4') AS "RUT Cliente",
    INITCAP(c.nombre || ' ' || c.apellido_paterno || ' ' || NVL(c.apellido_materno,'')) AS "Nombre Completo Cliente",
    NVL(c.direccion, '-') AS "Dirección Cliente",
    TO_CHAR(ROUND(NVL(c.renta,0)), '$999G999G999') AS "Renta Cliente",
    NVL(c.celular,'SIN CELULAR') AS "Celular Cliente",
    CASE 
        WHEN ROUND(NVL(c.renta,0)) > 500000 THEN 'TRAMO 1'
        WHEN ROUND(NVL(c.renta,0)) BETWEEN 400000 AND 500000 THEN 'TRAMO 2'
        WHEN ROUND(NVL(c.renta,0)) BETWEEN 200000 AND 399999 THEN 'TRAMO 3'
        ELSE 'TRAMO 4'
    END AS "Tramo Renta Cliente"
FROM cliente c
WHERE c.celular IS NOT NULL
  AND ROUND(NVL(c.renta,0)) BETWEEN 190000 AND 1200000
ORDER BY "Nombre Completo Cliente";

-- ----------------------------------------------------------
-- Arriendo Promedio por Tipo de Propiedad
-- ----------------------------------------------------------

SELECT 
    CASE p.tipo_propiedad
        WHEN 'A' THEN 'CASA'
        WHEN 'B' THEN 'DEPARTAMENTO'
        WHEN 'C' THEN 'LOCAL'
        WHEN 'D' THEN 'PARCELA SIN CASA'
        WHEN 'E' THEN 'PARCELA CON CASA'
    END AS "TIPO DE PROPIEDAD",
    COUNT(*) AS "TOTAL PROPIEDADES",
    ROUND(AVG(p.valor_arriendo)) AS "PROMEDIO ARRIENDO",
    ROUND(AVG(p.superficie)) AS "PROMEDIO SUPERFICIE",
    ROUND(AVG(p.valor_arriendo / p.superficie)) AS "ARRIENDO PROMEDIO x M2",
    CASE 
        WHEN AVG(p.valor_arriendo / p.superficie) < 5000 THEN 'ECONÓMICO'
        WHEN AVG(p.valor_arriendo / p.superficie) BETWEEN 5000 AND 10000 THEN 'MEDIO'
        ELSE 'ALTO'
    END AS "CLASIFICACIÓN"
FROM propiedad p
GROUP BY p.tipo_propiedad
HAVING AVG(p.valor_arriendo / p.superficie) > 1000
ORDER BY AVG(p.valor_arriendo / p.superficie) DESC;
