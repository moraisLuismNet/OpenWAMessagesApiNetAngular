# Dockerfile for the OpenWAMessagesApiNet application

# Compilation stage
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Skip XML doc downloads to reduce restore time
ENV NUGET_XMLDOC_MODE=off

# Ensure TLS 1.2 and CA certificates are current
RUN apt-get update -o Acquire::http::Timeout=30 -o Acquire::https::Timeout=30 -o Acquire::Retries=3 -y && \
    apt-get install -y --no-install-recommends ca-certificates curl && \
    update-ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Copy NuGet.config and csproj files to leverage Docker layer caching
COPY NuGet.config .
COPY OpenWAMessagesApiNet.Api/OpenWAMessagesApiNet.Api.csproj OpenWAMessagesApiNet.Api/
COPY OpenWAMessagesApiNet.Application/OpenWAMessagesApiNet.Application.csproj OpenWAMessagesApiNet.Application/
COPY OpenWAMessagesApiNet.Domain/OpenWAMessagesApiNet.Domain.csproj OpenWAMessagesApiNet.Domain/
COPY OpenWAMessagesApiNet.Infrastructure/OpenWAMessagesApiNet.Infrastructure.csproj OpenWAMessagesApiNet.Infrastructure/
RUN dotnet restore OpenWAMessagesApiNet.Api/OpenWAMessagesApiNet.Api.csproj

# Copy all source code
COPY . .
WORKDIR /src/OpenWAMessagesApiNet.Api
RUN dotnet build OpenWAMessagesApiNet.Api.csproj -c Release -o /app/build

# Publication stage
FROM build AS publish
RUN dotnet publish OpenWAMessagesApiNet.Api.csproj -c Release -o /app/publish

# Final stage
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app

# Update packages to address vulnerabilities
USER root
RUN apt-get update -o Acquire::http::Timeout=30 -o Acquire::https::Timeout=30 -o Acquire::Retries=3 && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*
USER app

COPY --from=publish /app/publish .

# Set environment variables
ENV ASPNETCORE_URLS=http://+:80
ENV ASPNETCORE_ENVIRONMENT=Production

EXPOSE 80
ENTRYPOINT ["dotnet", "OpenWAMessagesApiNet.Api.dll"]