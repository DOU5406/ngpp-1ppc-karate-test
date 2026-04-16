Feature: Retrieve SPA Consumer OAuth 2.0 Token

  Background:
    * configure ssl = true

  Scenario: Get access token
    Given url spa_consumer_token_url
    And header Content-Type = 'application/x-www-form-urlencoded'
    And form field grant_type = 'client_credentials'
    And form field client_id = spa_consumer_client_id
    And form field client_secret = spa_consumer_client_secret
    And form field scope = spa_consumer_scope
    When method post
    Then status 200
    * def access_token = response.access_token
