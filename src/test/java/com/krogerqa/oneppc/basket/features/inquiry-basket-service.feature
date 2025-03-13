Feature: inquiry call

  Background:
    * configure ssl = true
    * url 'https://api-ce.kroger.com/v1/connect/oauth2/token'
    * form field grant_type = 'client_credentials'
    * form field client_id = karate.properties['karate.basket_clientId']
    * form field client_secret = karate.properties['karate.basket_clientSecret']
    * form field scope = karate.properties['karate.basket_scope']
    * method Post
    * def accessToken = response.access_token


  Scenario: Call Basket Service Inquiry method
    Given url basket_service_host + 'inquiry'
    * header Content-Type = 'application/json'
    * header Accept = '*/*'
    * header Authorization = 'Bearer ' + accessToken
    * def basket_payload = __arg
    And request basket_payload
    When method Post
    Then status 200