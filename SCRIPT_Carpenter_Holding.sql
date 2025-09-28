
DROP TABLE compania CASCADE CONSTRAINTS;
DROP TABLE comuna CASCADE CONSTRAINTS;
DROP TABLE region CASCADE CONSTRAINTS;
DROP TABLE personal CASCADE CONSTRAINTS;
DROP TABLE dominio CASCADE CONSTRAINTS;
DROP TABLE idioma CASCADE CONSTRAINTS;
DROP TABLE estado_civil CASCADE CONSTRAINTS;
DROP TABLE genero CASCADE CONSTRAINTS;
DROP TABLE titulacion CASCADE CONSTRAINTS;
DROP TABLE titulo CASCADE CONSTRAINTS;
DROP SEQUENCE se_comuna_id_comuna;
DROP SEQUENCE se_compania_id_empresa;

--CREACION DE ENTIDADES FUERTES INDEPENDIENTES
CREATE TABLE region(
    id_region NUMBER GENERATED ALWAYS AS IDENTITY START WITH 7 INCREMENT BY 2 PRIMARY KEY,
    nombre_region VARCHAR2(25)NOT NULL
);

CREATE TABLE estado_civil (
    id_estado_civil VARCHAR2(2)PRIMARY KEY,
    detalle_est_civil VARCHAR2(25)NOT NULL
);

CREATE TABLE idioma (
    id_idioma NUMBER GENERATED ALWAYS AS IDENTITY START WITH 25 INCREMENT BY 3 PRIMARY KEY, 
    nombre_idioma VARCHAR2(30)NOT NULL
);

CREATE TABLE titulo (
    id_titulo VARCHAR2(3) PRIMARY KEY,
    detalle_titulo VARCHAR2(60)NOT NULL
);

CREATE TABLE genero (
    id_genero VARCHAR2(3) PRIMARY KEY,
    detalle_genero VARCHAR2(25) NOT NULL
);


--CREACION DE ENTIDADES FUERTES DEPENDIENTES
CREATE TABLE comuna (
    id_comuna NUMBER(5) PRIMARY KEY,
    nombre_comuna VARCHAR(25)NOT NULL,
    id_region NUMBER(2) NOT NULL,
    CONSTRAINT fk_comuna_region FOREIGN KEY(id_region)REFERENCES region(id_region) 
);

CREATE TABLE compania(
    id_empresa NUMBER(2) PRIMARY KEY,
    nombre_empresa VARCHAR2(25) NOT NULL,
    calle VARCHAR(50) NOT NULL,
    numeracion NUMBER(5) NOT NULL,
    renta_promedio NUMBER(10) NOT NULL,
    pct_aumento NUMBER(4,3),
    id_comuna NUMBER(5) NOT NULL,
    id_region NUMBER(2) NOT NULL,
    CONSTRAINT fk_compania_comuna FOREIGN KEY(id_comuna) REFERENCES comuna(id_comuna),
    CONSTRAINT fk_compania_region FOREIGN KEY(id_region) REFERENCES region(id_region),
    CONSTRAINT uk_empresa_unica UNIQUE(nombre_empresa)
);

CREATE TABLE personal(
    rut_persona NUMBER(8) PRIMARY KEY,
    dv_persona CHAR(1) NOT NULL,
    primer_nombre VARCHAR2(25) NOT NULL,
    segundo_nombre VARCHAR2(25),
    primer_apellido VARCHAR2(25)NOT NULL,
    segundo_apellido VARCHAR2(25) NOT NULL,
    fecha_contratacion DATE NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    email VARCHAR2(100),
    calle VARCHAR2(50) NOT NULL,
    numeracion NUMBER(5) NOT NULL,
    sueldo NUMBER(5) NOT NULL,
    id_comuna NUMBER(5) NOT NULL,
    id_region NUMBER(2) NOT NULL,
    id_genero VARCHAR2(3),
    id_estado_civil VARCHAR2(2),
    id_compania NUMBER(2) NOT NULL,
    rut_encargado NUMBER(8),
    CONSTRAINT fk_pers_comuna FOREIGN KEY(id_comuna) REFERENCES comuna(id_comuna),
    CONSTRAINT fk_pers_region FOREIGN KEY(id_region) REFERENCES region(id_region),
    CONSTRAINT fk_pers_genero FOREIGN KEY(id_genero) REFERENCES genero(id_genero),
    CONSTRAINT fk_pers_e_civil FOREIGN KEY(id_estado_civil) REFERENCES estado_civil(id_estado_civil),
    CONSTRAINT fk_pers_compania FOREIGN KEY(id_compania) REFERENCES compania(id_empresa),
    CONSTRAINT fk_pers_encargado FOREIGN KEY(rut_encargado) REFERENCES personal(rut_persona)
);


--CREACION DE ENTIDADES DEBILES
CREATE TABLE titulacion(
    id_titulo VARCHAR2(3)NOT NULL,
    persona_rut NUMBER(8)NOT NULL,
    fecha_titulacion DATE NOT NULL,
    CONSTRAINT fk_titulacion_titulo FOREIGN KEY(id_titulo) REFERENCES titulo(id_titulo),
    CONSTRAINT fk_titulacion_persona FOREIGN KEY(persona_rut) REFERENCES personal(rut_persona),
    CONSTRAINT pk_titulacion PRIMARY KEY(id_titulo,persona_rut)
);

CREATE TABLE dominio(
    id_idioma NUMBER(3) NOT NULL,
    rut_persona NUMBER(8) NOT NULL,
    nivel VARCHAR2(25) NOT NULL,
    CONSTRAINT fk_dominio_idioma FOREIGN KEY(id_idioma) REFERENCES idioma(id_idioma),
    CONSTRAINT fk_dominio_persona FOREIGN KEY(rut_persona) REFERENCES personal(rut_persona),
    CONSTRAINT pk_dominio PRIMARY KEY (id_idioma,rut_persona)
);


--CASO 2: MODIFICACION DEL MODELO, SE AGREGAN CONSTRAINT SOLICITADAS EN EL MODELO DE NEGOCIOS.
ALTER TABLE personal --SE ESTABLECE EL MAIL COMO CAMPO UNIQUE
ADD CONSTRAINT uk_email_unico UNIQUE(email);

ALTER TABLE personal -- SE AGREGA RESTRICCION DE OPCIONES PARA EL DIGITO VERIFICADOR
ADD CONSTRAINT ck_dv_disponible CHECK (dv_persona IN ('1','2','3','4','5','6','7','8','9','K'));

ALTER TABLE personal -- SE AGREGA RESTRICCION AL MONTO MINIMO QUE PUEDE TENER DE SUELDO UNA PERSONA
ADD CONSTRAINT ck_sueldo_minimo CHECK (sueldo >= 450000);



--CASO 3: POBLAMIENTO DE LA BASE DE DATOS
CREATE SEQUENCE se_comuna_id_comuna --SECUENCIA PARA LA COLUMNA ID_COMUNA EN TA TABLA COMUNA
START WITH 1101 INCREMENT BY 6;

CREATE SEQUENCE se_compania_id_empresa -- SECUENCIA PARA EL ID DE EMPRESA EN LA TABLA COMPANIA
START WITH 10 INCREMENT BY 5;


/*SE APLICAN IDENTITY PARA TABLAS TABLAS IDIOMA Y REGION EN SUS ID Y SE APLICAN LAS SECUENCIAS CREADAS PARA SUS RESPECTIVAS TABLAS*/
--POBLACION IDIOMA
INSERT INTO idioma (nombre_idioma) VALUES ('Ingles');
INSERT INTO idioma (nombre_idioma) VALUES ('Chino');
INSERT INTO idioma (nombre_idioma) VALUES ('Aleman');
INSERT INTO idioma (nombre_idioma) VALUES ('Espanol');
INSERT INTO idioma (nombre_idioma) VALUES ('Frances');

--POBLACION REGION
INSERT INTO region (nombre_region) VALUES('Arica y Parinacota');
INSERT INTO region (nombre_region) VALUES('Metropolitana');
INSERT INTO region (nombre_region) VALUES('La Araucania');

--POBLACION COMUNA
INSERT INTO comuna (id_comuna,nombre_comuna,id_region)VALUES(se_comuna_id_comuna.NEXTVAL,'Arica',7);
INSERT INTO comuna (id_comuna,nombre_comuna,id_region)VALUES(se_comuna_id_comuna.NEXTVAL,'Santiago',9);
INSERT INTO comuna (id_comuna,nombre_comuna,id_region)VALUES(se_comuna_id_comuna.NEXTVAL,'Temuco',11);

--POBLACION COMPANIA
INSERT INTO compania (id_empresa,nombre_empresa,calle,numeracion,renta_promedio,pct_aumento,id_comuna,id_region)
VALUES (se_compania_id_empresa.nextval,'CCyRojas','Amapolas',506,1857000,0.5,1101,7);

INSERT INTO compania (id_empresa,nombre_empresa,calle,numeracion,renta_promedio,pct_aumento,id_comuna,id_region)
VALUES (se_compania_id_empresa.nextval,'SenTTy','Los Alamos',3490,897000,0.025,1101,7);

INSERT INTO compania (id_empresa,nombre_empresa,calle,numeracion,renta_promedio,pct_aumento,id_comuna,id_region)
VALUES (se_compania_id_empresa.nextval,'Praxia LTDA','Las Camelias',11098,2157000,0.035,1107,9);

INSERT INTO compania (id_empresa,nombre_empresa,calle,numeracion,renta_promedio,pct_aumento,id_comuna,id_region)
VALUES (se_compania_id_empresa.nextval,'Tic spa','Flores S.A',4357,857000,null,1107,9);

INSERT INTO compania (id_empresa,nombre_empresa,calle,numeracion,renta_promedio,pct_aumento,id_comuna,id_region)
VALUES (se_compania_id_empresa.nextval,'Santana LTDA','Av. Vicuña Mackena',106,757000,0.015,1101,7);

INSERT INTO compania (id_empresa,nombre_empresa,calle,numeracion,renta_promedio,pct_aumento,id_comuna,id_region)
VALUES (se_compania_id_empresa.nextval,'Flores y Asociados','Pedro Latorre',557,589000,0.015,1107,9);

INSERT INTO compania (id_empresa,nombre_empresa,calle,numeracion,renta_promedio,pct_aumento,id_comuna,id_region)
VALUES (se_compania_id_empresa.nextval,'J.A. Hoffman','Latina D.32',509,1857000,0.025,1113,11);

INSERT INTO compania (id_empresa,nombre_empresa,calle,numeracion,renta_promedio,pct_aumento,id_comuna,id_region)
VALUES (se_compania_id_empresa.nextval,'Cagliari D.','Alameda',206,1857000,null,1107,9);

INSERT INTO compania (id_empresa,nombre_empresa,calle,numeracion,renta_promedio,pct_aumento,id_comuna,id_region)
VALUES (se_compania_id_empresa.nextval,'Rojas Hnos. LTDA','Sucre',106,957000,0.005,1113,11);

INSERT INTO compania (id_empresa,nombre_empresa,calle,numeracion,renta_promedio,pct_aumento,id_comuna,id_region)
VALUES (se_compania_id_empresa.nextval,'Friends P.S.A.','Suecia',506,857000,0.015,1113,11);


--GENERAR INFORME #1
SELECT nombre_empresa AS "Nombre Empresa",calle || ' '|| numeracion AS "Direccion",
renta_promedio AS "Renta Promedio",renta_promedio * (1 +  pct_aumento) AS "Simulacion de renta" FROM compania
ORDER BY "Renta Promedio" DESC , "Nombre Empresa" ASC;

--GENERAR INFORME #2
SELECT id_empresa AS "Codigo",nombre_empresa AS "Empresa",renta_promedio AS "Prom renta actual",pct_aumento + 0.15 AS "Pct aumentado en 15%",
renta_promedio * (pct_aumento + 0.15) || ' %' AS "Renta aumentada" FROM compania
ORDER BY "Prom renta actual" ASC, "Empresa" DESC;



/*Correcciones propias, dejaré comentadas posibles mejoras a implementar.
TABLA TITULO= agregar constraint a descripcion de titulo para que no se repitan titulos.
TABLA GENERO= agregar constraint unique o check para no repetir genero.
TABLA IDIOMA= agregar constraint unique a nombre de idioma.
TABLA ESTADO_CIVIL = agregar unique a descripcion_estado civil.
TABLA REGION = definir nombre_region como una UK.
REVISION DE PKS VARCHAR, OPCION DE TRANSFORMAR A NUMBER PARA OPTIMIZAR MEMORIA.

REDUNDANCIA EN PK REGION SEGUN MODELO RELACIONAL ENTREGADO.(MEJORAR DEFINIENDO UNA PK COMPUESTA EN LA TABLA COMUNA "ID_REION,ID_COMUNA")
PARA ABARCAR LOS CASOS EN QUE LA COMUNA SE REPITA EN DISTINTAS REGIONES.
*/