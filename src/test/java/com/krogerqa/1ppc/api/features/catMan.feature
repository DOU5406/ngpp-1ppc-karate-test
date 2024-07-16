Feature: categoryManager API Validation

  Background:
    * configure ssl = true
    * def date = Java.type('com.krogerqa.catman.testUtil')

  @smoke @regression @catman
  Scenario: To get family tree info details
    Given url catManUrl + '/v1/api/category-management/family-tree'
    And header Content-Type = 'application/json; charset=utf-8'
    And header Authorization = BearerToken
    When method GET
    Then status 200
    And assert response.data != null
