Feature: base Trailer api

  Background:
    * configure ssl = true

  @positive_call
  Scenario: Produce upsert_price_info event in desp
    Given url support_metrics_producer_host+'uploadFile'
    And multipart file file = __arg
    When method Post
    Then status 200

  @negative_call
  Scenario: Produce upsert_price_info event in desp
    Given url support_metrics_producer_host+'uploadFile'
    And multipart file file = __arg
    When method Post
    Then status 400