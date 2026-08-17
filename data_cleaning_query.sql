-- Objectives:
--- Standardize date format
--- Populate PropertyAddress Null values
--- Break down addresses into individual columns
--- Standardize all "SoldAsVacant" values to either "Yes" or "No"
--- Remove duplicates
--- Remove unused columns

-- Standardize Date Format
Select
	SaleDate,
	Convert(Date, SaleDate)
From dbo.nashville_housing

Alter table dbo.nashville_housing
Add AlteredSaleDate Date

Update dbo.nashville_housing
Set AlteredSaleDate = Convert(Date, SaleDate)

Select 
	AlteredSaleDate
From dbo.nashville_housing


-- Populate Null PropertyAddress values
Select
	PropertyAddress
From dbo.nashville_housing
Where PropertyAddress Is Null

Select
	tempA.ParcelID,
	tempA.PropertyAddress,
	tempB.ParcelID,
	tempB.PropertyAddress,
	IsNull(tempA.PropertyAddress, tempB.PropertyAddress)
From dbo.nashville_housing tempA
Join dbo.nashville_housing tempB
On tempA.ParcelID = tempB.ParcelID
And tempA.UniqueID <> tempB.UniqueID
Where tempA.PropertyAddress Is Null

Update tempA
Set tempA.PropertyAddress = tempB.PropertyAddress
From dbo.nashville_housing tempA
Join dbo.nashville_housing tempB
On tempA.ParcelID = tempB.ParcelID
And tempA.UniqueID <> tempB.UniqueID
Where tempA.PropertyAddress Is Null


-- Breaking down addresses into individual columns (Address, City, State)
--- PropertyAddress
Select
	PropertyAddress
From dbo.nashville_housing

Select
	Substring(PropertyAddress, 1, CharIndex(',', PropertyAddress)-1) As Address,
	Substring(PropertyAddress, CharIndex(',', PropertyAddress)+1, Len(PropertyAddress)) As City
From dbo.nashville_housing

Alter Table dbo.nashville_housing
Add PropertySplitAddress Nvarchar(50), PropertySplitCity Nvarchar(50)

Update dbo.nashville_housing
Set 
	PropertySplitAddress = Substring(PropertyAddress, 1, CharIndex(',', PropertyAddress)-1),
	PropertySplitCity = Substring(PropertyAddress, CharIndex(',', PropertyAddress)+1, Len(PropertyAddress))


--- OwnerAddress
Select
	OwnerAddress
From dbo.nashville_housing

Select
	ParseName(Replace(OwnerAddress, ',', '.'), 3) As OwnerSplitAddress,
	ParseName(Replace(OwnerAddress, ',', '.'), 2) As OwnerSplitCity,
	ParseName(Replace(OwnerAddress, ',', '.'), 1) As OwnerSplitState
From dbo.nashville_housing

Alter Table dbo.nashville_housing
Add OwnerSplitAddress Nvarchar(50), OwnerSplitCity Nvarchar(50), OwnerSplitState Nvarchar(50)

Update dbo.nashville_housing
Set 
	OwnerSplitAddress = ParseName(Replace(OwnerAddress, ',', '.'), 3),
	OwnerSplitCity = ParseName(Replace(OwnerAddress, ',', '.'), 2),
	OwnerSplitState = ParseName(Replace(OwnerAddress, ',', '.'), 1)


-- Standardize all "SoldAsVacant" values to either "Yes" or "No"
Select
	Distinct(SoldAsVacant),
	Count(SoldAsVacant) As ValueCount
From dbo.nashville_housing
Group By SoldAsVacant
Order By ValueCount

Update dbo.nashville_housing
Set
SoldAsVacant = Case 
	When SoldAsVacant = 'Y' Then 'Yes'
	When SoldAsVacant = 'N' Then 'No'
	Else SoldAsVacant
	End


-- Remove duplicates
With rowNumberCTE As (
Select *,
Row_Number() Over (
			Partition By 
			ParcelID,
			PropertyAddress,
			SaleDate,
			SalePrice,
			LegalReference
			Order By
			UniqueID) row_num
From dbo.nashville_housing
)

Delete
From rowNumberCTE
Where row_num > 1


-- Drop unused columns
Alter Table dbo.nashville_housing
Drop Column PropertyAddress, OwnerAddress, TaxDistrict

Alter Table dbo.nashville_housing
Drop Column SaleDate

