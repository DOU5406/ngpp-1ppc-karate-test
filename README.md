# 1PPC Karate Test Automation Framework
[1PP Test Strategy](https://kroger.atlassian.net/wiki/spaces/NGPP/pages/55977087/1PPC+QA+Strategy)

## In Scope
1PPC Azure applications
1. Non-Posh
    * National (Regular/Promo)
    * EPC
    * SPA
2. POSH
3. Regional
4. Harris Teeter
5. Basket Service
6. Pricing Service

## Usage
### Maven commands
#### Install
> mvn clean install -Dmaven.test.skip=true -f pom.xml

#### Test
Note! update command with valid DB credentials
> mvn clean test --settings settings.xml -Dtest=SmokeTestRunner -Dkarate.env=stage "-Dkarate.options=--tags @regression --tags ~@maintenance" -Dkarate.cassandra_username= -Dkarate.cassandra_password= -Dkarate.msqlserver_username= -Dkarate.msqlserver_password= -f pom.xml

#### QMetry import
> mvn exec:java
