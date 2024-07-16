Feature: Use OAuth to generate bearer token based on client id and client credentials

  Background:
    * def OAuthUrl = "https://federation.kroger.com/identity/oauth/token?grant_type=client_credentials"

  Scenario: Get OAuth Bearer Token DSL
    * configure ssl = true
    Given url  OAuthUrl
    * header Authorization = 'Basic MzkyNy1uZ3BwcWEtZGV2OjkwYzZlNWJlLWU4MzItNGE2NC05ZDY5LTFlZGY1ZTk5Y2Q1YQ=='
    When method post
    Then status 200
    * def BearerToken = 'Bearer ' + response.access_token


