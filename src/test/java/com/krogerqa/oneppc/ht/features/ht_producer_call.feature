Feature: HT Producer Service call

  Background:
    * configure ssl = true
    # Retrieve OAuth 2.0 token
    * def tokenResult = karate.call(ht_feature_path + 'ht_producer_token.feature')
    * def accessToken = tokenResult.access_token

  Scenario: Produce Pricing Service call and return pricing service response to interact with it in other feature files
    Given url ht_producer_host + "/pos"
    And header Content-Type = 'application/json'
    And header Authorization = 'Bearer ' + accessToken
    * def body = __arg
    And request body
    When method Post
    Then status 200
    * def responseData = response
    * def pricingResponse = { response: responseData }