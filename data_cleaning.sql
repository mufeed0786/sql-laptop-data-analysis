------------------------------------------------------------
-- View the raw dataset
------------------------------------------------------------
SELECT * FROM laptops_backup;

------------------------------------------------------------
-- Create a backup of the dataset before cleaning
------------------------------------------------------------
CREATE TABLE laptops_backup1 LIKE laptops_backup;

INSERT INTO laptops_backup1
SELECT * FROM laptops_backup;

------------------------------------------------------------
-- Check the size of the table
------------------------------------------------------------
SELECT data_length/1024
FROM information_schema.tables
WHERE table_schema = 'laptop'
AND table_name = 'laptops_backup';

------------------------------------------------------------
-- Rename incorrect column name
------------------------------------------------------------
ALTER TABLE laptops_backup 
RENAME COLUMN `Unnamed: 0` TO `Index`;

------------------------------------------------------------
-- Check if there are rows where every column is NULL
------------------------------------------------------------
SELECT *
FROM laptops_backup
WHERE Company IS NULL
AND TypeName IS NULL
AND Inches IS NULL
AND ScreenResolution IS NULL
AND Cpu IS NULL
AND Ram IS NULL
AND Memory IS NULL
AND Gpu IS NULL
AND OpSys IS NULL
AND Weight IS NULL
AND Price IS NULL;

------------------------------------------------------------
-- Remove duplicate rows
------------------------------------------------------------
DELETE FROM laptops_backup
WHERE `Index` NOT IN
(
SELECT MIN(`Index`)
FROM laptops_backup
GROUP BY Company,TypeName,Inches,ScreenResolution,
Cpu,Ram,Memory,Gpu,OpSys,Weight,Price
);

------------------------------------------------------------
-- Convert screen size to decimal
------------------------------------------------------------
ALTER TABLE laptops_backup
MODIFY COLUMN Inches DECIMAL(10,1);

------------------------------------------------------------
-- Clean RAM column (remove 'GB')
------------------------------------------------------------
SELECT DISTINCT Ram FROM laptops_backup;

UPDATE laptops_backup
SET Ram = REPLACE(Ram,'GB','');

ALTER TABLE laptops_backup
MODIFY COLUMN Ram INT;

------------------------------------------------------------
-- Clean Weight column (remove 'kg')
------------------------------------------------------------
UPDATE laptops_backup
SET Weight = REPLACE(Weight,'kg','');

SELECT DISTINCT Weight FROM laptops_backup;

-- Replace invalid values
UPDATE laptops_backup
SET Weight = NULL
WHERE Weight = '?' OR Weight = '';

-- Convert datatype
ALTER TABLE laptops_backup
MODIFY COLUMN Weight DECIMAL(10,2);

------------------------------------------------------------
-- Check rows where conversion produced warnings
------------------------------------------------------------
SHOW WARNINGS;

SELECT `Index`,Weight
FROM laptops_backup
WHERE `Index` IN (68,102,340,447,653,1157,1184);

------------------------------------------------------------
-- Round price values and convert datatype
------------------------------------------------------------
UPDATE laptops_backup
SET Price = ROUND(Price);

ALTER TABLE laptops_backup
MODIFY COLUMN Price INT;

------------------------------------------------------------
-- Standardize Operating System categories
------------------------------------------------------------
SELECT DISTINCT OpSys FROM laptops_backup;

UPDATE laptops_backup
SET OpSys =
CASE
WHEN OpSys LIKE '%mac%' THEN 'macos'
WHEN OpSys LIKE '%windows%' THEN 'windows'
WHEN OpSys LIKE '%linux%' THEN 'linux'
WHEN OpSys LIKE '%NoOS%' THEN 'N/A'
ELSE 'other'
END;

------------------------------------------------------------
-- Extract GPU information
------------------------------------------------------------
ALTER TABLE laptops_backup
ADD COLUMN gpu_brand VARCHAR(255) AFTER Gpu,
ADD COLUMN gpu_name VARCHAR(255) AFTER gpu_brand;

-- Extract GPU brand
UPDATE laptops_backup
SET gpu_brand = SUBSTRING_INDEX(Gpu,' ',1);

-- Extract GPU model
UPDATE laptops_backup
SET gpu_name = TRIM(REPLACE(Gpu,gpu_brand,''));

-- Remove original column
ALTER TABLE laptops_backup
DROP COLUMN Gpu;

------------------------------------------------------------
-- Extract CPU information
------------------------------------------------------------
ALTER TABLE laptops_backup
ADD COLUMN cpu_brand VARCHAR(255) AFTER Cpu,
ADD COLUMN cpu_name VARCHAR(255) AFTER cpu_brand,
ADD COLUMN cpu_speed DECIMAL(10,2) AFTER cpu_name;

-- CPU brand
UPDATE laptops_backup
SET cpu_brand = SUBSTRING_INDEX(Cpu,' ',1);

-- CPU speed
UPDATE laptops_backup
SET cpu_speed =
CAST(REPLACE(SUBSTRING_INDEX(Cpu,' ',-1),'GHz','') AS DECIMAL(10,2));

-- CPU name
UPDATE laptops_backup
SET cpu_name =
REPLACE(
REPLACE(Cpu,cpu_brand,''),
SUBSTRING_INDEX(REPLACE(Cpu,cpu_brand,''),' ',-1),
''
);

-- Remove original column
ALTER TABLE laptops_backup
DROP COLUMN Cpu;

------------------------------------------------------------
-- Extract screen resolution
------------------------------------------------------------
ALTER TABLE laptops_backup
ADD COLUMN resolution_width INT AFTER ScreenResolution,
ADD COLUMN resolution_height INT AFTER resolution_width;

UPDATE laptops_backup
SET resolution_width =
SUBSTRING_INDEX(SUBSTRING_INDEX(ScreenResolution,' ',-1),'x',1),
resolution_height =
SUBSTRING_INDEX(SUBSTRING_INDEX(ScreenResolution,' ',-1),'x',-1);

------------------------------------------------------------
-- Detect touchscreen laptops
------------------------------------------------------------
ALTER TABLE laptops_backup
ADD COLUMN touchscreen INT AFTER resolution_height;

UPDATE laptops_backup
SET touchscreen = ScreenResolution LIKE '%Touch%';

-- Remove original column
ALTER TABLE laptops_backup
DROP COLUMN ScreenResolution;

------------------------------------------------------------
-- Clean CPU name
------------------------------------------------------------
UPDATE laptops_backup
SET cpu_name = SUBSTRING_INDEX(TRIM(cpu_name),' ',2);

------------------------------------------------------------
-- Extract storage information
------------------------------------------------------------
ALTER TABLE laptops_backup
ADD COLUMN memory_type VARCHAR(255) AFTER Memory,
ADD COLUMN primary_storage INT AFTER memory_type,
ADD COLUMN secondary_storage INT AFTER primary_storage;

-- Detect storage type
UPDATE laptops_backup
SET memory_type =
CASE
WHEN Memory LIKE '%SSD%' AND Memory LIKE '%HDD%' THEN 'Hybrid'
WHEN Memory LIKE '%SSD%' THEN 'SSD'
WHEN Memory LIKE '%HDD%' THEN 'HDD'
WHEN Memory LIKE '%Flash Storage%' THEN 'Flash Storage'
WHEN Memory LIKE '%Hybrid%' THEN 'Hybrid'
ELSE NULL
END;

------------------------------------------------------------
-- Extract storage sizes
------------------------------------------------------------
UPDATE laptops_backup
SET primary_storage =
REGEXP_SUBSTR(SUBSTRING_INDEX(Memory,'+',1),'[0-9]+'),
secondary_storage =
CASE
WHEN Memory LIKE '%+%' THEN
REGEXP_SUBSTR(SUBSTRING_INDEX(Memory,'+',-1),'[0-9]+')
ELSE 0
END;

------------------------------------------------------------
-- Convert TB to GB
------------------------------------------------------------
UPDATE laptops_backup
SET primary_storage =
CASE WHEN primary_storage <= 2 THEN primary_storage*1024
ELSE primary_storage END,
secondary_storage =
CASE WHEN secondary_storage <= 2 THEN secondary_storage*1024
ELSE secondary_storage END;

------------------------------------------------------------
-- Remove unnecessary column
------------------------------------------------------------
ALTER TABLE laptops_backup
DROP COLUMN gpu_name;