SELECT*
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
order by 3,4

--SELECT*
--FROM PortfolioProject..CovidVaccinations
--order by 3,4

-- Select Data that we are going to bbe using 


SELECT Location,date,total_cases, new_cases, total_deaths, population
FROM PortfolioProject..CovidDeaths
order by 1,2


-- Looking at Total Cases vs Total Deaths
--Shows likelihood of dying if you contract covid in your country

SELECT Location,date,total_cases, total_deaths,(total_deaths/total_cases)*100 as DeathPercentage
FROM PortfolioProject..CovidDeaths
WHERE location like '%states%'
order by 1,2


--  Looking at Total Cases vs Population 
-- Shows of pereentage of population got Covid 

SELECT Location,date,Population,total_cases,(total_cases/population)*100 as PercentagePopulationInfected
FROM PortfolioProject..CovidDeaths
WHERE location like '%states%' AND total_cases IS NOT NULL
order by 1,2



-- Looking at countries with Highest Infection Rate compared to ppopulation

SELECT Location,Population,MAX(total_cases) AS Highest_Infection_count,MAX((total_cases/population))*100 PercentagePopulationInfected
FROM PortfolioProject..CovidDeaths
--WHERE location like '%states%'
GROUP BY Location,Population
order by PercentagePopulationInfected desc


-- Showing the countries with the Highest death Count Per Population

SELECT Location,Max(cast(total_deaths as INT)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
--WHERE location like '%states%'
GROUP BY Location
order by TotalDeathCount desc

--LETS BREAK THINGS DOWN BY CONTINENT



-- Showing the continents with the Highest Death count


SELECT continent,Max(cast(total_deaths as INT)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT  NULL
--WHERE location like '%states%'
GROUP BY continent
order by TotalDeathCount desc


--Global Numbers


SELECT SUM(new_cases) AS total_cases,SUM(cast(new_deaths AS INT)) AS total_deaths,
SUM(cast(new_deaths as INT))/SUM(New_Cases)*100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
--WHERE location like '%states%'
WHERE continent IS NOT NULL
order by 1,2


--Looking at Total Population vs Vaccination


SELECT dea.continent, dea.location,dea.date,dea.population,vac.new_vaccinations
,SUM(CONVERT(int, vac.new_vaccinations )) OVER (Partition by dea.Location order by dea.location,dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
FROM portfolioProject..CovidDeaths AS dea
JOIN portfolioProject..CovidVaccinations AS vac
   ON dea.location = vac.location
   and dea.date =vac.date
WHERE dea.continent IS NOT NULL 
ORDER BY 1,2,3


-- USE CTE (Continent, Location,Date ,Population,RollingPeopleVaccinated)
WITH PopvsVac(Continent, Location,Date ,Population,new_vaccinations,RollingPeopleVaccinated)
AS
(
SELECT dea.continent, dea.location,dea.date,dea.population,vac.new_vaccinations
,SUM(CONVERT(int, vac.new_vaccinations )) OVER (Partition by dea.Location order by dea.location,dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
FROM portfolioProject..CovidDeaths AS dea
JOIN portfolioProject..CovidVaccinations AS vac
   ON dea.location = vac.location
   and dea.date =vac.date
WHERE dea.continent IS NOT NULL 
ORDER BY 1,2,3
)

SELECT*
FROM 


WITH PopvsVac(Continent, Location,Date ,Population,new_vaccinations,RollingPeopleVaccinated)
AS
(
SELECT dea.continent, dea.location,dea.date,dea.population,vac.new_vaccinations
,SUM(CONVERT(int, vac.new_vaccinations )) OVER (Partition by dea.Location order by dea.location,dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
FROM portfolioProject..CovidDeaths AS dea
JOIN portfolioProject..CovidVaccinations AS vac
   ON dea.location = vac.location
   and dea.date =vac.date
WHERE dea.continent IS NOT NULL 
--ORDER BY 1,2,3
)

SELECT*, (RollingPeopleVaccinated/Population)*100
FROM PopvsVac


-- Temp Table

DROP TABLE IF EXISTS #PercentPopulationVaccinated

Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
RollingPeopleVaccinated numeric
)

SELECT dea.continent, dea.location,dea.date,dea.population,vac.new_vaccinations
,SUM(CONVERT(int, vac.new_vaccinations )) OVER (Partition by dea.Location order by dea.location,dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
FROM portfolioProject..CovidDeaths AS dea
JOIN portfolioProject..CovidVaccinations AS vac
   ON dea.location = vac.location
   and dea.date =vac.date
WHERE dea.continent IS NOT NULL 
--ORDER BY 1,2,3

SELECT*, (RollingPeopleVaccinated/Population)*100
FROM #PercentPopulationVaccinated

--Creating View to store data for later visualizations

CREATE VIEW  PercentPopulationVaccinated AS
SELECT dea.continent, dea.location,dea.date,dea.population,vac.new_vaccinations
,SUM(CONVERT(int, vac.new_vaccinations )) OVER (Partition by dea.Location order by dea.location,dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
FROM portfolioProject..CovidDeaths AS dea
JOIN portfolioProject..CovidVaccinations AS vac
   ON dea.location = vac.location
   and dea.date =vac.date
WHERE dea.continent IS NOT NULL 
--ORDER BY 1,2,3


SELECT*
FROM PercentPopulationVaccinated
