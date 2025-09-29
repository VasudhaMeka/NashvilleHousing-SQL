select *
from NashvilleHousingAnalysis.dbo.NashvilleHousing;

-- Standardize the date format

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'NashvilleHousing'
AND COLUMN_NAME = 'SaleDate';

alter table NashvilleHousing
alter column SaleDate Date;

-- Populate Property Address Data

select *
from NashvilleHousingAnalysis.dbo.NashvilleHousing
order by ParcelID;

-- Checking for null values

select PropertyAddress
from NashvilleHousingAnalysis.dbo.NashvilleHousing
where PropertyAddress is null;

Select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress,b.PropertyAddress)
From NashvilleHousingAnalysis.dbo.NashvilleHousing a
JOIN NashvilleHousingAnalysis.dbo.NashvilleHousing b
	on a.ParcelID = b.ParcelID -- We're joining rows where the ParcelID is the same, meaning they refer to the same property parcel.
	AND a.[UniqueID ] <> b.[UniqueID ] -- UniqueID is different, meaning these are different records/entries for the same property.
Where a.PropertyAddress is null;

-- We join records where the ParcelID is the same but UniqueID is different.
-- This ensures that we are matching a row with missing data (a) to another row (b) that may have the correct data.

Update a
SET PropertyAddress = ISNULL(a.PropertyAddress,b.PropertyAddress)
From NashvilleHousingAnalysis.dbo.NashvilleHousing a
JOIN NashvilleHousingAnalysis.dbo.NashvilleHousing b
	on a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
Where a.PropertyAddress is null

-- Checking for null values

select PropertyAddress
from NashvilleHousingAnalysis.dbo.NashvilleHousing
where PropertyAddress is null;

-- Breaking out Address into Individual Columns (Address, City, State)


Select PropertyAddress
From NashvilleHousingAnalysis.dbo.NashvilleHousing;


SELECT
SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1 ) as Address
, SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1 , LEN(PropertyAddress)) as Address
From NashvilleHousingAnalysis.dbo.NashvilleHousing;


ALTER TABLE NashvilleHousing
Add PropertySplitAddress Nvarchar(255);

Update NashvilleHousing
SET PropertySplitAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1 );


ALTER TABLE NashvilleHousing
Add PropertySplitCity Nvarchar(255);

Update NashvilleHousing
SET PropertySplitCity = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1 , LEN(PropertyAddress));

Select *
From NashvilleHousingAnalysis.dbo.NashvilleHousing;

Select OwnerAddress
From NashvilleHousingAnalysis.dbo.NashvilleHousing;


Select
PARSENAME(REPLACE(OwnerAddress, ',', '.') , 3)
,PARSENAME(REPLACE(OwnerAddress, ',', '.') , 2)
,PARSENAME(REPLACE(OwnerAddress, ',', '.') , 1)
From NashvilleHousingAnalysis.dbo.NashvilleHousing



ALTER TABLE NashvilleHousing
Add OwnerSplitAddress Nvarchar(255);

Update NashvilleHousing
SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.') , 3);


ALTER TABLE NashvilleHousing
Add OwnerSplitCity Nvarchar(255);

Update NashvilleHousing
SET OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress, ',', '.') , 2);



ALTER TABLE NashvilleHousing
Add OwnerSplitState Nvarchar(255);

Update NashvilleHousing
SET OwnerSplitState = PARSENAME(REPLACE(OwnerAddress, ',', '.') , 1)

Select *
From NashvilleHousingAnalysis.dbo.NashvilleHousing;

-- Change Y and N to Yes and No in "Sold as Vacant" field


Select Distinct(SoldAsVacant), Count(SoldAsVacant)
From NashvilleHousingAnalysis.dbo.NashvilleHousing
Group by SoldAsVacant
order by 2




Select SoldAsVacant
, CASE When SoldAsVacant = 'Y' THEN 'Yes'
	   When SoldAsVacant = 'N' THEN 'No'
	   ELSE SoldAsVacant
	   END
From NashvilleHousingAnalysis.dbo.NashvilleHousing


Update NashvilleHousing
SET SoldAsVacant = CASE When SoldAsVacant = 'Y' THEN 'Yes'
	   When SoldAsVacant = 'N' THEN 'No'
	   ELSE SoldAsVacant
	   END

-- Remove Duplicates

WITH RowNumCTE AS(
Select *,
	ROW_NUMBER() OVER (
	PARTITION BY ParcelID,
				 PropertyAddress,
				 SalePrice,
				 SaleDate,
				 LegalReference
				 ORDER BY
					UniqueID
					) row_num

From NashvilleHousingAnalysis.dbo.NashvilleHousing

--order by ParcelID
)
Select *
From RowNumCTE
Where row_num > 1
Order by PropertyAddress;



Select *
From NashvilleHousingAnalysis.dbo.NashvilleHousing;

-- Delete Unused Columns



Select *
From NashvilleHousingAnalysis.dbo.NashvilleHousing;


ALTER TABLE NashvilleHousingAnalysis.dbo.NashvilleHousing
DROP COLUMN OwnerAddress, TaxDistrict, PropertyAddress;






