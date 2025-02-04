Feature: inquiry call

  Background:
    * configure ssl = true
    * url 'https://api-ce.kroger.com/v1/connect/oauth2/token'
    * form field grant_type = 'client_credentials'
    * form field client_id = '1ppcbasketservice-59ed499993c5fc80462f1852f33957344345508767992131183'
    * form field client_secret = 'CerSXJPOs0UwuYGG5WtyLd30wOkjZ0nDR3RWmRvL'
    * form field scope = 'urn:com:kroger:loyalty:basket:price:read'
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