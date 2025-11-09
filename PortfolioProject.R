library(data.table)
library(sqldf)

sqldf("Select *
      From CovidDeaths
      Where continent is not null
      Order By 3,4")

sqldf("Select *
     From CovidVaccinations
     Order By 3,4")

#Select data that we are going to use

sqldf("Select Location, date, total_cases, new_cases, total_deaths, population
      From CovidDeaths
      Order By 1,2")

#Looking at total cases vs total deaths

sqldf("Select Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as death_percentage
      From CovidDeaths
      Where Location like '%states%'
      Order By 1,2")

#Looking at total cases vs population

sqldf("Select Location, date, population, total_cases, (total_cases/population)*100 as percent_population_infected
      From CovidDeaths
      Where Location like '%states%'
      Order By 1,2")

#Looking at countries with highest infection rate compared to population

sqldf("Select Location, population, max(total_cases) as HighestInfectionCount, max((total_cases/population))*100 as percent_population_infected
      From CovidDeaths
      Group By Location, population
      Order By percent_population_infected desc")

#Look at highest death count per country

sqldf("Select Location, max(total_deaths) as total_death_count
      From CovidDeaths
      Where continent is not null
      Group By Location
      Order By total_death_count desc")

#breaking things down by continent

# Showing continents with the highest death count per population

sqldf("Select continent, max(total_deaths) as TotalDeathCount
      From CovidDeaths
      Where continent is not null
      Group By continent
      Order By TotalDeathCount desc")

# global numbers

sqldf("Select date, sum(new_cases) as total_cases, sum(new_deaths) as total_deaths, sum(new_deaths)/sum(new_cases)*100 as death_percentage
      From CovidDeaths 
      Where continent is not null
      Group by date
      Order By 1,2")

sqldf("Select date, sum(new_cases) as total_cases, sum(new_deaths) as total_deaths, sum(new_deaths)/sum(new_cases)*100 as death_percentage
      From CovidDeaths 
      Where continent is not null
      Order By 1,2")

#total population vs vaccinations

sqldf("SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM(vac.new_vaccinations) OVER (PARTITION by dea.location ORDER BY dea.location, dea.date) AS rolling_people_vaccinated
      FROM CovidDeaths dea
      JOIN CovidVaccinations vac
        ON dea.location = vac.location
        AND dea.date = vac.date
      WHERE dea.continent is not null
      ORDER BY 2, 3
      LIMIT 200 OFFSET 749")

#use CTE

sqldf("With pop_vs_vac (Continent, Location, Date, Population, new_vaccinations, rolling_people_vaccinated)
      As
      ( 
      SELECT dea.continent, dea.location, date(dea.date, 'unixepoch') AS Date, dea.population, vac.new_vaccinations, 
      SUM(vac.new_vaccinations) OVER (PARTITION by dea.location ORDER BY dea.location, dea.date) AS rolling_people_vaccinated
      FROM CovidDeaths dea
      JOIN CovidVaccinations vac
      ON dea.location = vac.location
      AND dea.date = vac.date
      WHERE dea.continent is not null
      LIMIT 200 OFFSET 749
      )
      Select *, (rolling_people_vaccinated/population)*100
      From pop_vs_vac
      ")

#create new table

percent_population_vaccinated <- sqldf("
WITH pop_vs_vac AS (
    SELECT 
        dea.continent, dea.location, date(dea.date, 'unixepoch') AS Date,   dea.population, vac.new_vaccinations, 
        SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.date) AS rolling_people_vaccinated
    FROM CovidDeaths dea
    JOIN CovidVaccinations vac
        ON dea.location = vac.location
       AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
    LIMIT 200 OFFSET 749
)
SELECT *,
    (rolling_people_vaccinated / population) * 100 AS percent_vaccinated
FROM pop_vs_vac
")

head(percent_population_vaccinated, 200)


