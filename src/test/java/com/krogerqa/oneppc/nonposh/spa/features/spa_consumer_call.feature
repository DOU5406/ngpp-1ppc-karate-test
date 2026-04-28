Feature: SPA Consumer API call

Background:
  * configure ssl = true
  * def tokenResult = karate.call(spa_feature_path + 'spa_consumer_token.feature')
  * def accessToken = tokenResult.access_token

Scenario: Call SPA Consumer API
  Given url non_posh_host + 'spa/spaConsumer'
  And header Content-Type = 'application/json'
  And header Authorization = 'Bearer ' + accessToken

  * def isWrapped = __arg.requestBody != null
  * def requestBody = isWrapped ? __arg.requestBody : __arg
  * def expectedStatus = isWrapped && __arg.expectedStatus != null ? __arg.expectedStatus : 200

  And request requestBody
  When method post
  * match responseStatus == expectedStatus

  * def statusCode = responseStatus
  * def responseData = response