
-- Standardizing Date Formats 

SELECT *
FROM Portfolio_Project..HousingData

SELECT 
	SaleDate,
	TRY_CONVERT(DATE, SaleDate) AS SaleDateConverted
FROM Portfolio_Project..HousingData

ALTER TABLE Portfolio_Project..HousingData
ADD SaleDateConverted DATE;

UPDATE Portfolio_Project..HousingData
SET SaleDateConverted = TRY_CONVERT(DATE, SaleDate)

-- Handling Missing Data

UPDATE a
SET a.PropertyAddress = b.PropertyAddress
FROM Portfolio_Project..HousingData a 
JOIN Portfolio_Project..HousingData b
	ON a.ParcelID = b.ParcelID
	AND a.UniqueID <> b.UniqueID
WHERE a.PropertyAddress IS NULL; 

-- Checking Query (Handling Missing Data)
SELECT PropertyAddress
FROM Portfolio_Project..HousingData
WHERE PropertyAddress IS NOT NULL 

-- Splitting Columns 

SELECT
    SUBSTRING(
        PropertyAddress,
        1,
        CHARINDEX(',', PropertyAddress) - 1
    ) AS PropertyStreet
FROM Portfolio_Project..HousingData;

--2
SELECT
    SUBSTRING(
        PropertyAddress,
        CHARINDEX(',', PropertyAddress) + 1,
        LEN(PropertyAddress)
    ) AS PropertyCity
FROM Portfolio_Project..HousingData;


SELECT
    LTRIM(
        SUBSTRING(
            PropertyAddress,
            CHARINDEX(',', PropertyAddress) + 1,
            LEN(PropertyAddress)
        )
    ) AS PropertyCity
FROM Portfolio_Project..HousingData;

--3
ALTER TABLE Portfolio_Project..HousingData
ADD PropertyStreet NVARCHAR(255);


UPDATE Portfolio_Project..HousingData
SET PropertyStreet =
    SUBSTRING(
        PropertyAddress,
        1,
        CHARINDEX(',', PropertyAddress) - 1
    );

--4
ALTER TABLE Portfolio_Project..HousingData
ADD PropertyCity NVARCHAR(255);

UPDATE Portfolio_Project..HousingData
SET PropertyCity =
    LTRIM(
        SUBSTRING(
            PropertyAddress,
            CHARINDEX(',', PropertyAddress) + 1,
            LEN(PropertyAddress)
        )
    );


SELECT *
FROM Portfolio_Project..HousingData
-- WHERE PropertyCity IS NOT NULL 

--Using PARSENAME for Spliting

SELECT
    OwnerAddress,
    PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3) AS OwnerStreet,
    PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2) AS OwnerCity,
    PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1) AS OwnerState
FROM Portfolio_Project..HousingData;

ALTER TABLE Portfolio_Project..HousingData
ADD OwnerStreet NVARCHAR(255),
    OwnerCity NVARCHAR(255),
    OwnerState NVARCHAR(50);


UPDATE Portfolio_Project..HousingData
SET
    OwnerStreet = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3),
    OwnerCity   = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2),
    OwnerState  = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1);


UPDATE Portfolio_Project..HousingData
SET
    OwnerStreet = LTRIM(PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3)),
    OwnerCity   = LTRIM(PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2)),
    OwnerState  = LTRIM(PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1));

SELECT *
FROM Portfolio_Project..HousingData

--Standardizing Values 

SELECT Distinct (SoldAsVacant)
FROM Portfolio_Project..HousingData


UPDATE Portfolio_Project..HousingData
SET SoldAsVacant = 
CASE 
    WHEN SoldAsVacant = 'Y' THEN 'YES'
    WHEN SoldAsVacant = 'N' THEN 'NO'
    ELSE SoldAsVacant
END;

--Removing Duplicates 

WITH RowNumCTE AS
(
    SELECT *,
            ROW_NUMBER() OVER
            (
                PARTITION BY ParcelID,
                        PropertyAddress,
                        SalePrice,
                        SaleDate,
                        LegalReference
                ORDER BY UniqueID
            ) AS row_num
        FROM Portfolio_Project..HousingData
    )
    SELECT *
    FROM RowNumCTE
    WHERE row_num > 1;

--Dropping Unused Columns
ALTER TABLE Portfolio_Project..HousingData
DROP COLUMN OwnerAddress, PropertyAddress