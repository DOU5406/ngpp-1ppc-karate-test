Feature: Desp consumer

  Background:
    * def DespConsumer = Java.type('com.krogerqa.oneppc.utils.DespConsumer')

  Scenario: Initiate Desp consumer
    * def desp_consumer = new DespConsumer()