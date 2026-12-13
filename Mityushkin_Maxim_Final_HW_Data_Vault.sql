-- 1. Создание схем
CREATE SCHEMA IF NOT EXISTS postgresql.dds;
CREATE SCHEMA IF NOT EXISTS postgresql.stg_tpch_tiny;

-- 2. Хабы
CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.hub_region (
        region_hk     VARCHAR(64) PRIMARY KEY,
        regionkey     BIGINT NOT NULL UNIQUE,
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.hub_nation (
        nation_hk     VARCHAR(64) PRIMARY KEY,
        nationkey     BIGINT NOT NULL UNIQUE,
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.hub_customer (
        customer_hk   VARCHAR(64) PRIMARY KEY,
        custkey       BIGINT NOT NULL UNIQUE,
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.hub_supplier (
        supplier_hk   VARCHAR(64) PRIMARY KEY,
        suppkey       BIGINT NOT NULL UNIQUE,
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.hub_part (
        part_hk       VARCHAR(64) PRIMARY KEY,
        partkey       BIGINT NOT NULL UNIQUE,
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.hub_order (
        order_hk      VARCHAR(64) PRIMARY KEY,
        orderkey      BIGINT NOT NULL UNIQUE,
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL
    )
');

-- 3. Линки
CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.link_nation_region (
        nation_region_hk VARCHAR(64) PRIMARY KEY,
        nation_hk        VARCHAR(64) NOT NULL REFERENCES dds.hub_nation(nation_hk),
        region_hk        VARCHAR(64) NOT NULL REFERENCES dds.hub_region(region_hk),
        load_dts         TIMESTAMP(6) NOT NULL,
        record_source    VARCHAR(32) NOT NULL,
        UNIQUE (nation_hk, region_hk)
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.link_customer_nation (
        customer_nation_hk VARCHAR(64) PRIMARY KEY,
        customer_hk        VARCHAR(64) NOT NULL REFERENCES dds.hub_customer(customer_hk),
        nation_hk          VARCHAR(64) NOT NULL REFERENCES dds.hub_nation(nation_hk),
        load_dts           TIMESTAMP(6) NOT NULL,
        record_source      VARCHAR(32) NOT NULL,
        UNIQUE (customer_hk, nation_hk)
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.link_supplier_nation (
        supplier_nation_hk VARCHAR(64) PRIMARY KEY,
        supplier_hk        VARCHAR(64) NOT NULL REFERENCES dds.hub_supplier(supplier_hk),
        nation_hk          VARCHAR(64) NOT NULL REFERENCES dds.hub_nation(nation_hk),
        load_dts           TIMESTAMP(6) NOT NULL,
        record_source      VARCHAR(32) NOT NULL,
        UNIQUE (supplier_hk, nation_hk)
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.link_order_customer (
        order_customer_hk VARCHAR(64) PRIMARY KEY,
        order_hk          VARCHAR(64) NOT NULL REFERENCES dds.hub_order(order_hk),
        customer_hk       VARCHAR(64) NOT NULL REFERENCES dds.hub_customer(customer_hk),
        load_dts          TIMESTAMP(6) NOT NULL,
        record_source     VARCHAR(32) NOT NULL,
        UNIQUE (order_hk, customer_hk)
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.link_partsupp (
        partsupp_hk   VARCHAR(64) PRIMARY KEY,
        part_hk       VARCHAR(64) NOT NULL REFERENCES dds.hub_part(part_hk),
        supplier_hk   VARCHAR(64) NOT NULL REFERENCES dds.hub_supplier(supplier_hk),
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL,
        UNIQUE (part_hk, supplier_hk)
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.link_lineitem (
        lineitem_hk   VARCHAR(64) PRIMARY KEY,
        order_hk      VARCHAR(64) NOT NULL REFERENCES dds.hub_order(order_hk),
        part_hk       VARCHAR(64) NOT NULL REFERENCES dds.hub_part(part_hk),
        supplier_hk   VARCHAR(64) NOT NULL REFERENCES dds.hub_supplier(supplier_hk),
        linenumber    INTEGER NOT NULL CHECK (linenumber > 0),
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL,
        UNIQUE (order_hk, linenumber),
        FOREIGN KEY (part_hk, supplier_hk)
            REFERENCES dds.link_partsupp(part_hk, supplier_hk)
    )
');

-- 4. Сателлиты
CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.sat_region (
        region_hk     VARCHAR(64) NOT NULL REFERENCES dds.hub_region(region_hk),
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL,
        hashdiff      VARCHAR(64) NOT NULL,
        name          TEXT NOT NULL,
        src_comment   TEXT NOT NULL,
        PRIMARY KEY (region_hk, load_dts)
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.sat_nation (
        nation_hk     VARCHAR(64) NOT NULL REFERENCES dds.hub_nation(nation_hk),
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL,
        hashdiff      VARCHAR(64) NOT NULL,
        name          TEXT NOT NULL,
        src_comment   TEXT NOT NULL,
        PRIMARY KEY (nation_hk, load_dts)
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.sat_customer (
        customer_hk   VARCHAR(64) NOT NULL REFERENCES dds.hub_customer(customer_hk),
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL,
        hashdiff      VARCHAR(64) NOT NULL,
        name          TEXT NOT NULL,
        address       TEXT NOT NULL,
        phone         TEXT NOT NULL,
        acctbal       DECIMAL(15,2) NOT NULL,
        mktsegment    TEXT NOT NULL,
        src_comment   TEXT NOT NULL,
        PRIMARY KEY (customer_hk, load_dts)
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.sat_supplier (
        supplier_hk   VARCHAR(64) NOT NULL REFERENCES dds.hub_supplier(supplier_hk),
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL,
        hashdiff      VARCHAR(64) NOT NULL,
        name          TEXT NOT NULL,
        address       TEXT NOT NULL,
        phone         TEXT NOT NULL,
        acctbal       DECIMAL(15,2) NOT NULL,
        src_comment   TEXT NOT NULL,
        PRIMARY KEY (supplier_hk, load_dts)
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.sat_part (
        part_hk       VARCHAR(64) NOT NULL REFERENCES dds.hub_part(part_hk),
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL,
        hashdiff      VARCHAR(64) NOT NULL,
        name          TEXT NOT NULL,
        mfgr          TEXT NOT NULL,
        brand         TEXT NOT NULL,
        part_type     TEXT NOT NULL,
        part_size     INTEGER NOT NULL,
        container     TEXT NOT NULL,
        retailprice   DECIMAL(15,2) NOT NULL,
        src_comment   TEXT NOT NULL,
        PRIMARY KEY (part_hk, load_dts)
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.sat_order (
        order_hk      VARCHAR(64) NOT NULL REFERENCES dds.hub_order(order_hk),
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL,
        hashdiff      VARCHAR(64) NOT NULL,
        orderstatus   TEXT NOT NULL,
        totalprice    DECIMAL(15,2) NOT NULL,
        orderdate     DATE NOT NULL,
        orderpriority TEXT NOT NULL,
        clerk         TEXT NOT NULL,
        shippriority  INTEGER NOT NULL,
        src_comment   TEXT NOT NULL,
        PRIMARY KEY (order_hk, load_dts)
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.sat_partsupp (
        partsupp_hk   VARCHAR(64) NOT NULL REFERENCES dds.link_partsupp(partsupp_hk),
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL,
        hashdiff      VARCHAR(64) NOT NULL,
        availqty      INTEGER NOT NULL,
        supplycost    DECIMAL(15,2) NOT NULL,
        src_comment   TEXT NOT NULL,
        PRIMARY KEY (partsupp_hk, load_dts)
    )
');

CALL postgresql.system.execute(query => '
    CREATE TABLE IF NOT EXISTS dds.sat_lineitem (
        lineitem_hk   VARCHAR(64) NOT NULL REFERENCES dds.link_lineitem(lineitem_hk),
        load_dts      TIMESTAMP(6) NOT NULL,
        record_source VARCHAR(32) NOT NULL,
        hashdiff      VARCHAR(64) NOT NULL,
        quantity      DECIMAL(15,2) NOT NULL,
        extendedprice DECIMAL(15,2) NOT NULL,
        discount      DECIMAL(5,2) NOT NULL,
        tax           DECIMAL(5,2) NOT NULL,
        returnflag    TEXT NOT NULL,
        linestatus    TEXT NOT NULL,
        shipdate      DATE NOT NULL,
        commitdate    DATE NOT NULL,
        receiptdate   DATE NOT NULL,
        shipinstruct  TEXT NOT NULL,
        shipmode      TEXT NOT NULL,
        src_comment   TEXT NOT NULL,
        PRIMARY KEY (lineitem_hk, load_dts)
    )
');

-- 5. Параметры загрузки
DROP TABLE IF EXISTS postgresql.stg_tpch_tiny.batch;
EXECUTE IMMEDIATE
    'CREATE TABLE postgresql.stg_tpch_tiny.batch AS
     SELECT CAST(? AS DATE) AS order_day,
            CAST(current_timestamp(6) AT TIME ZONE ''UTC''
                 AS TIMESTAMP(6)) AS load_dts'
USING CAST(NULL AS DATE);
-- USING DATE '1995-03-15';

-- 6. Промежуточный слой
-- 6.1. Заказы
DROP TABLE IF EXISTS postgresql.stg_tpch_tiny.orders;
CREATE TABLE postgresql.stg_tpch_tiny.orders AS
WITH src AS (
    SELECT
        t.orderkey, t.custkey, t.orderstatus,
        CAST(t.totalprice AS DECIMAL(15,2)) AS totalprice,
        t.orderdate, t.orderpriority, t.clerk, t.shippriority,
        t."comment" AS src_comment,
        b.load_dts,
        'tpch.tiny.orders' AS record_source
    FROM tpch.tiny.orders t
    CROSS JOIN postgresql.stg_tpch_tiny.batch b
    WHERE b.order_day IS NULL
       OR t.orderdate = b.order_day
)
SELECT
    src.*,
    to_hex(sha256(to_utf8(format('order|%s', orderkey)))) AS order_hk,
    to_hex(sha256(to_utf8(format('order_customer|%s|%s', orderkey, custkey)))) AS order_customer_hk,
    to_hex(sha256(to_utf8(json_format(CAST(ARRAY[
        orderstatus,
        CAST(totalprice AS VARCHAR),
        CAST(orderdate AS VARCHAR),
        orderpriority, clerk,
        CAST(shippriority AS VARCHAR),
        src_comment
    ] AS JSON))))) AS hashdiff
FROM src;

-- 6.2. Позиции заказов
DROP TABLE IF EXISTS postgresql.stg_tpch_tiny.lineitem;
CREATE TABLE postgresql.stg_tpch_tiny.lineitem AS
WITH src AS (
    SELECT
        t.orderkey, t.linenumber, t.partkey, t.suppkey,
        CAST(t.quantity AS DECIMAL(15,2)) AS quantity,
        CAST(t.extendedprice AS DECIMAL(15,2)) AS extendedprice,
        CAST(t.discount AS DECIMAL(5,2)) AS discount,
        CAST(t.tax AS DECIMAL(5,2)) AS tax,
        t.returnflag, t.linestatus, t.shipdate, t.commitdate, t.receiptdate, t.shipinstruct, t.shipmode,
        t."comment" AS src_comment,
        o.load_dts,
        'tpch.tiny.lineitem' AS record_source
    FROM tpch.tiny.lineitem t
    JOIN postgresql.stg_tpch_tiny.orders o
        ON o.orderkey = t.orderkey
)
SELECT
    src.*,
    to_hex(sha256(to_utf8(
        format(
            'lineitem|%s|%s|%s|%s',
            orderkey,
            linenumber,
            partkey,
            suppkey
        )
    ))) AS lineitem_hk,
    to_hex(sha256(to_utf8(json_format(CAST(ARRAY[
        CAST(quantity AS VARCHAR),
        CAST(extendedprice AS VARCHAR),
        CAST(discount AS VARCHAR),
        CAST(tax AS VARCHAR),
        returnflag, linestatus,
        CAST(shipdate AS VARCHAR),
        CAST(commitdate AS VARCHAR),
        CAST(receiptdate AS VARCHAR),
        shipinstruct, shipmode, src_comment
    ] AS JSON))))) AS hashdiff
FROM src;

-- 6.3. Предложения поставщиков
DROP TABLE IF EXISTS postgresql.stg_tpch_tiny.partsupp;
CREATE TABLE postgresql.stg_tpch_tiny.partsupp AS
WITH src AS (
    SELECT
        t.partkey, t.suppkey, t.availqty,
        CAST(t.supplycost AS DECIMAL(15,2)) AS supplycost,
        t."comment" AS src_comment,
        b.load_dts,
        'tpch.tiny.partsupp' AS record_source
    FROM tpch.tiny.partsupp t
    CROSS JOIN postgresql.stg_tpch_tiny.batch b
    LEFT JOIN (
        SELECT DISTINCT
            partkey,
            suppkey
        FROM postgresql.stg_tpch_tiny.lineitem
    ) l
        ON t.partkey = l.partkey
       AND t.suppkey = l.suppkey
    WHERE b.order_day IS NULL
       OR l.partkey IS NOT NULL
)
SELECT
    src.*,
    to_hex(sha256(to_utf8(format('partsupp|%s|%s', partkey, suppkey)))) AS partsupp_hk,
    to_hex(sha256(to_utf8(json_format(CAST(ARRAY[
        CAST(availqty AS VARCHAR),
        CAST(supplycost AS VARCHAR),
        src_comment
    ] AS JSON))))) AS hashdiff
FROM src;

-- 6.4. Покупатели
DROP TABLE IF EXISTS postgresql.stg_tpch_tiny.customer;
CREATE TABLE postgresql.stg_tpch_tiny.customer AS
WITH src AS (
    SELECT
        t.custkey, t.nationkey, t.name, t.address, t.phone,
        CAST(t.acctbal AS DECIMAL(15,2)) AS acctbal,
        t.mktsegment,
        t."comment" AS src_comment,
        b.load_dts,
        'tpch.tiny.customer' AS record_source
    FROM tpch.tiny.customer t
    CROSS JOIN postgresql.stg_tpch_tiny.batch b
    WHERE b.order_day IS NULL
       OR t.custkey IN (SELECT custkey FROM postgresql.stg_tpch_tiny.orders)
)
SELECT
    src.*,
    to_hex(sha256(to_utf8(format('customer|%s', custkey)))) AS customer_hk,
    to_hex(sha256(to_utf8(format('customer_nation|%s|%s', custkey, nationkey)))) AS customer_nation_hk,
    to_hex(sha256(to_utf8(json_format(CAST(ARRAY[
        name, address, phone,
        CAST(acctbal AS VARCHAR),
        mktsegment, src_comment
    ] AS JSON))))) AS hashdiff
FROM src;

-- 6.5. Поставщики
DROP TABLE IF EXISTS postgresql.stg_tpch_tiny.supplier;
CREATE TABLE postgresql.stg_tpch_tiny.supplier AS
WITH src AS (
    SELECT
        t.suppkey, t.nationkey, t.name, t.address, t.phone,
        CAST(t.acctbal AS DECIMAL(15,2)) AS acctbal,
        t."comment" AS src_comment,
        b.load_dts,
        'tpch.tiny.supplier' AS record_source
    FROM tpch.tiny.supplier t
    CROSS JOIN postgresql.stg_tpch_tiny.batch b
    WHERE b.order_day IS NULL
       OR t.suppkey IN (SELECT suppkey FROM postgresql.stg_tpch_tiny.lineitem)
)
SELECT
    src.*,
    to_hex(sha256(to_utf8(format('supplier|%s', suppkey)))) AS supplier_hk,
    to_hex(sha256(to_utf8(format('supplier_nation|%s|%s', suppkey, nationkey)))) AS supplier_nation_hk,
    to_hex(sha256(to_utf8(json_format(CAST(ARRAY[
        name, address, phone,
        CAST(acctbal AS VARCHAR),
        src_comment
    ] AS JSON))))) AS hashdiff
FROM src;

-- 6.6. Товары
DROP TABLE IF EXISTS postgresql.stg_tpch_tiny.part;
CREATE TABLE postgresql.stg_tpch_tiny.part AS
WITH src AS (
    SELECT
        t.partkey, t.name, t.mfgr, t.brand,
        t."type" AS part_type,
        t."size" AS part_size,
        t.container,
        CAST(t.retailprice AS DECIMAL(15,2)) AS retailprice,
        t."comment" AS src_comment,
        b.load_dts,
        'tpch.tiny.part' AS record_source
    FROM tpch.tiny.part t
    CROSS JOIN postgresql.stg_tpch_tiny.batch b
    WHERE b.order_day IS NULL
       OR t.partkey IN (SELECT partkey FROM postgresql.stg_tpch_tiny.lineitem)
)
SELECT
    src.*,
    to_hex(sha256(to_utf8(format('part|%s', partkey)))) AS part_hk,
    to_hex(sha256(to_utf8(json_format(CAST(ARRAY[
        name, mfgr, brand, part_type,
        CAST(part_size AS VARCHAR),
        container,
        CAST(retailprice AS VARCHAR),
        src_comment
    ] AS JSON))))) AS hashdiff
FROM src;

-- 6.7. Страны
DROP TABLE IF EXISTS postgresql.stg_tpch_tiny.nation;
CREATE TABLE postgresql.stg_tpch_tiny.nation AS
WITH src AS (
    SELECT
        t.nationkey, t.regionkey, t.name,
        t."comment" AS src_comment,
        b.load_dts,
        'tpch.tiny.nation' AS record_source
    FROM tpch.tiny.nation t
    CROSS JOIN postgresql.stg_tpch_tiny.batch b
    WHERE b.order_day IS NULL
       OR t.nationkey IN (
           SELECT nationkey
           FROM postgresql.stg_tpch_tiny.customer
           UNION
           SELECT nationkey
           FROM postgresql.stg_tpch_tiny.supplier
       )
)
SELECT
    src.*,
    to_hex(sha256(to_utf8(format('nation|%s', nationkey)))) AS nation_hk,
    to_hex(sha256(to_utf8(format('nation_region|%s|%s', nationkey, regionkey)))) AS nation_region_hk,
    to_hex(sha256(to_utf8(json_format(CAST(ARRAY[
        name, src_comment
    ] AS JSON))))) AS hashdiff
FROM src;

-- 6.8. Регионы
DROP TABLE IF EXISTS postgresql.stg_tpch_tiny.region;
CREATE TABLE postgresql.stg_tpch_tiny.region AS
WITH src AS (
    SELECT
        t.regionkey, t.name,
        t."comment" AS src_comment,
        b.load_dts,
        'tpch.tiny.region' AS record_source
    FROM tpch.tiny.region t
    CROSS JOIN postgresql.stg_tpch_tiny.batch b
    WHERE b.order_day IS NULL
       OR t.regionkey IN (SELECT regionkey FROM postgresql.stg_tpch_tiny.nation)
)
SELECT
    src.*,
    to_hex(sha256(to_utf8(format('region|%s', regionkey)))) AS region_hk,
    to_hex(sha256(to_utf8(json_format(CAST(ARRAY[
        name, src_comment
    ] AS JSON))))) AS hashdiff
FROM src;

-- 7. Загрузка хабов
-- 7.1. Регионы
INSERT INTO postgresql.dds.hub_region (region_hk, regionkey, load_dts, record_source)
SELECT s.region_hk, s.regionkey, s.load_dts, s.record_source
FROM postgresql.stg_tpch_tiny.region s
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.hub_region h
    WHERE h.region_hk = s.region_hk
);

-- 7.2. Страны
INSERT INTO postgresql.dds.hub_nation (nation_hk, nationkey, load_dts, record_source)
SELECT s.nation_hk, s.nationkey, s.load_dts, s.record_source
FROM postgresql.stg_tpch_tiny.nation s
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.hub_nation h
    WHERE h.nation_hk = s.nation_hk
);

-- 7.3. Покупатели
INSERT INTO postgresql.dds.hub_customer (customer_hk, custkey, load_dts, record_source)
SELECT s.customer_hk, s.custkey, s.load_dts, s.record_source
FROM postgresql.stg_tpch_tiny.customer s
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.hub_customer h
    WHERE h.customer_hk = s.customer_hk
);

-- 7.4. Поставщики
INSERT INTO postgresql.dds.hub_supplier (supplier_hk, suppkey, load_dts, record_source)
SELECT s.supplier_hk, s.suppkey, s.load_dts, s.record_source
FROM postgresql.stg_tpch_tiny.supplier s
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.hub_supplier h
    WHERE h.supplier_hk = s.supplier_hk
);

-- 7.5. Товары
INSERT INTO postgresql.dds.hub_part (part_hk, partkey, load_dts, record_source)
SELECT s.part_hk, s.partkey, s.load_dts, s.record_source
FROM postgresql.stg_tpch_tiny.part s
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.hub_part h
    WHERE h.part_hk = s.part_hk
);

-- 7.6. Заказы
INSERT INTO postgresql.dds.hub_order (order_hk, orderkey, load_dts, record_source)
SELECT s.order_hk, s.orderkey, s.load_dts, s.record_source
FROM postgresql.stg_tpch_tiny.orders s
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.hub_order h
    WHERE h.order_hk = s.order_hk
);

-- 8. Загрузка линков
-- 8.1. Страна - регион
INSERT INTO postgresql.dds.link_nation_region (
    nation_region_hk, nation_hk, region_hk, load_dts, record_source
)
SELECT s.nation_region_hk, n.nation_hk, r.region_hk, s.load_dts, s.record_source
FROM postgresql.stg_tpch_tiny.nation s
JOIN postgresql.dds.hub_nation n ON n.nationkey = s.nationkey
JOIN postgresql.dds.hub_region r ON r.regionkey = s.regionkey
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.link_nation_region l
    WHERE l.nation_region_hk = s.nation_region_hk
);

-- 8.2. Покупатель - страна
INSERT INTO postgresql.dds.link_customer_nation (
    customer_nation_hk, customer_hk, nation_hk, load_dts, record_source
)
SELECT s.customer_nation_hk, c.customer_hk, n.nation_hk, s.load_dts, s.record_source
FROM postgresql.stg_tpch_tiny.customer s
JOIN postgresql.dds.hub_customer c ON c.custkey = s.custkey
JOIN postgresql.dds.hub_nation n ON n.nationkey = s.nationkey
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.link_customer_nation l
    WHERE l.customer_nation_hk = s.customer_nation_hk
);

-- 8.3. Поставщик - страна
INSERT INTO postgresql.dds.link_supplier_nation (
    supplier_nation_hk, supplier_hk, nation_hk, load_dts, record_source
)
SELECT s.supplier_nation_hk, v.supplier_hk, n.nation_hk, s.load_dts, s.record_source
FROM postgresql.stg_tpch_tiny.supplier s
JOIN postgresql.dds.hub_supplier v ON v.suppkey = s.suppkey
JOIN postgresql.dds.hub_nation n ON n.nationkey = s.nationkey
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.link_supplier_nation l
    WHERE l.supplier_nation_hk = s.supplier_nation_hk
);

-- 8.4. Заказ - покупатель
INSERT INTO postgresql.dds.link_order_customer (
    order_customer_hk, order_hk, customer_hk, load_dts, record_source
)
SELECT s.order_customer_hk, o.order_hk, c.customer_hk, s.load_dts, s.record_source
FROM postgresql.stg_tpch_tiny.orders s
JOIN postgresql.dds.hub_order o ON o.orderkey = s.orderkey
JOIN postgresql.dds.hub_customer c ON c.custkey = s.custkey
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.link_order_customer l
    WHERE l.order_customer_hk = s.order_customer_hk
);

-- 8.5. Товар - поставщик
INSERT INTO postgresql.dds.link_partsupp (partsupp_hk, part_hk, supplier_hk, load_dts, record_source)
SELECT s.partsupp_hk, p.part_hk, v.supplier_hk, s.load_dts, s.record_source
FROM postgresql.stg_tpch_tiny.partsupp s
JOIN postgresql.dds.hub_part p ON p.partkey = s.partkey
JOIN postgresql.dds.hub_supplier v ON v.suppkey = s.suppkey
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.link_partsupp l
    WHERE l.partsupp_hk = s.partsupp_hk
);

-- 8.6. Позиции заказов
INSERT INTO postgresql.dds.link_lineitem (
    lineitem_hk, order_hk, part_hk, supplier_hk, linenumber, load_dts, record_source
)
SELECT s.lineitem_hk, o.order_hk, p.part_hk, v.supplier_hk, s.linenumber, s.load_dts, s.record_source
FROM postgresql.stg_tpch_tiny.lineitem s
JOIN postgresql.dds.hub_order o ON o.orderkey = s.orderkey
JOIN postgresql.dds.hub_part p ON p.partkey = s.partkey
JOIN postgresql.dds.hub_supplier v ON v.suppkey = s.suppkey
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.link_lineitem l
    WHERE l.lineitem_hk = s.lineitem_hk
);

-- 9. Загрузка сателлитов
-- 9.1. Регионы
CALL postgresql.system.execute(query => '
    INSERT INTO dds.sat_region (region_hk, load_dts, record_source, hashdiff, name, src_comment)
    SELECT s.region_hk, s.load_dts, s.record_source, s.hashdiff, s.name, s.src_comment
    FROM stg_tpch_tiny.region s
    WHERE s.hashdiff IS DISTINCT FROM (
        SELECT v.hashdiff
        FROM dds.sat_region v
        WHERE v.region_hk = s.region_hk
        ORDER BY v.load_dts DESC
        LIMIT 1
    )
');

-- 9.2. Страны
CALL postgresql.system.execute(query => '
    INSERT INTO dds.sat_nation (nation_hk, load_dts, record_source, hashdiff, name, src_comment)
    SELECT s.nation_hk, s.load_dts, s.record_source, s.hashdiff, s.name, s.src_comment
    FROM stg_tpch_tiny.nation s
    WHERE s.hashdiff IS DISTINCT FROM (
        SELECT v.hashdiff
        FROM dds.sat_nation v
        WHERE v.nation_hk = s.nation_hk
        ORDER BY v.load_dts DESC
        LIMIT 1
    )
');

-- 9.3. Покупатели
CALL postgresql.system.execute(query => '
    INSERT INTO dds.sat_customer (
        customer_hk, load_dts, record_source, hashdiff, name, address, phone, acctbal, mktsegment,
        src_comment
    )
    SELECT
        s.customer_hk, s.load_dts, s.record_source, s.hashdiff, s.name, s.address, s.phone, s.acctbal,
        s.mktsegment, s.src_comment
    FROM stg_tpch_tiny.customer s
    WHERE s.hashdiff IS DISTINCT FROM (
        SELECT v.hashdiff
        FROM dds.sat_customer v
        WHERE v.customer_hk = s.customer_hk
        ORDER BY v.load_dts DESC
        LIMIT 1
    )
');

-- 9.4. Поставщики
CALL postgresql.system.execute(query => '
    INSERT INTO dds.sat_supplier (
        supplier_hk, load_dts, record_source, hashdiff, name, address, phone, acctbal, src_comment
    )
    SELECT
        s.supplier_hk, s.load_dts, s.record_source, s.hashdiff, s.name, s.address, s.phone, s.acctbal,
        s.src_comment
    FROM stg_tpch_tiny.supplier s
    WHERE s.hashdiff IS DISTINCT FROM (
        SELECT v.hashdiff
        FROM dds.sat_supplier v
        WHERE v.supplier_hk = s.supplier_hk
        ORDER BY v.load_dts DESC
        LIMIT 1
    )
');

-- 9.5. Товары
CALL postgresql.system.execute(query => '
    INSERT INTO dds.sat_part (
        part_hk, load_dts, record_source, hashdiff, name, mfgr, brand, part_type, part_size,
        container, retailprice, src_comment
    )
    SELECT
        s.part_hk, s.load_dts, s.record_source, s.hashdiff, s.name, s.mfgr, s.brand, s.part_type,
        s.part_size, s.container, s.retailprice, s.src_comment
    FROM stg_tpch_tiny.part s
    WHERE s.hashdiff IS DISTINCT FROM (
        SELECT v.hashdiff
        FROM dds.sat_part v
        WHERE v.part_hk = s.part_hk
        ORDER BY v.load_dts DESC
        LIMIT 1
    )
');

-- 9.6. Заказы
CALL postgresql.system.execute(query => '
    INSERT INTO dds.sat_order (
        order_hk, load_dts, record_source, hashdiff, orderstatus, totalprice, orderdate,
        orderpriority, clerk, shippriority, src_comment
    )
    SELECT
        s.order_hk, s.load_dts, s.record_source, s.hashdiff, s.orderstatus, s.totalprice, s.orderdate,
        s.orderpriority, s.clerk, s.shippriority, s.src_comment
    FROM stg_tpch_tiny.orders s
    WHERE s.hashdiff IS DISTINCT FROM (
        SELECT v.hashdiff
        FROM dds.sat_order v
        WHERE v.order_hk = s.order_hk
        ORDER BY v.load_dts DESC
        LIMIT 1
    )
');

-- 9.7. Предложения поставщиков
CALL postgresql.system.execute(query => '
    INSERT INTO dds.sat_partsupp (
        partsupp_hk, load_dts, record_source, hashdiff, availqty, supplycost, src_comment
    )
    SELECT s.partsupp_hk, s.load_dts, s.record_source, s.hashdiff, s.availqty, s.supplycost, s.src_comment
    FROM stg_tpch_tiny.partsupp s
    WHERE s.hashdiff IS DISTINCT FROM (
        SELECT v.hashdiff
        FROM dds.sat_partsupp v
        WHERE v.partsupp_hk = s.partsupp_hk
        ORDER BY v.load_dts DESC
        LIMIT 1
    )
');

-- 9.8. Позиции заказов
CALL postgresql.system.execute(query => '
    INSERT INTO dds.sat_lineitem (
        lineitem_hk, load_dts, record_source, hashdiff, quantity, extendedprice, discount, tax,
        returnflag, linestatus, shipdate, commitdate, receiptdate, shipinstruct, shipmode, src_comment
    )
    SELECT
        s.lineitem_hk, s.load_dts, s.record_source, s.hashdiff, s.quantity, s.extendedprice,
        s.discount, s.tax, s.returnflag, s.linestatus, s.shipdate, s.commitdate, s.receiptdate,
        s.shipinstruct, s.shipmode, s.src_comment
    FROM stg_tpch_tiny.lineitem s
    WHERE s.hashdiff IS DISTINCT FROM (
        SELECT v.hashdiff
        FROM dds.sat_lineitem v
        WHERE v.lineitem_hk = s.lineitem_hk
        ORDER BY v.load_dts DESC
        LIMIT 1
    )
');
