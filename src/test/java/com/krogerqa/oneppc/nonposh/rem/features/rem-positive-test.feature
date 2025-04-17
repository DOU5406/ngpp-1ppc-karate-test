Feature: Positive test cases for REM API
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event        | divisionID | storeID | activeFlag | facilityID |
      | 'REM_UPSERT' | '989'      | '98989' | 'Y'        | '99999'    |
      | 'REM_UPSERT' | '988'      | '98988' | 'N'        | '99998'    |
      | 'REM_UPSERT' | '988'      | '98988' | 'Y'        | '99997'    |


    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  #----------------------------------------------------Scenario 1----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @smoke @regression
  Scenario: Validate REM API successfully creates a new facilityID
    Given karate.log(payloads_array[0])
    * def division = payloads_array[0].divisionID
    * def store = payloads_array[0].storeID
    * def activeFlag = payloads_array[0].activeFlag
    * def facility = payloads_array[0].facilityID

    #Cleaning out the existing data with division_id and store_id
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_dlt_facility_id_xref', {"division_id": division, "store_id": store})

    #Produce REM_UPSERT message
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/rem/features/rem.feature', payloads_array[0])

    #Get row from one_ppc_dlt_facility_id_xref table
    And def facility_id_xref_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref_row', {"division": division, "store": store, "facility_id": facility}).dlt_facility_id_xref_row

    #Validate record was successfully inserted into one_ppc_dlt_facility_id_xref table
    Then match facility_id_xref_row.division_id == division
    And match facility_id_xref_row.store_id == store
    And match facility_id_xref_row.active_flag == activeFlag
    And match facility_id_xref_row.close_dt == "null"
    And match facility_id_xref_row.facility_id == facility
    * def actual_modified_ts = parser.parseDate(facility_id_xref_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match facility_id_xref_row.open_dt == "null"

    #Cleaning out the existing data with division_id and store_id
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_dlt_facility_id_xref', {"division_id": division, "store_id": store})


  #----------------------------------------------------Scenario 2----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: Validate REM API successfully updates a facilityID
    Given karate.log(payloads_array[1])
    * def division = payloads_array[1].divisionID
    * def store = payloads_array[1].storeID
    * def activeFlag = payloads_array[1].activeFlag
    * def facility = payloads_array[1].facilityID

    #Cleaning out the existing data with division_id and store_id
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_dlt_facility_id_xref', {"division_id": division, "store_id": store})

    #Produce REM_UPSERT message
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/rem/features/rem.feature', payloads_array[1])

    #Get row from one_ppc_dlt_facility_id_xref table
    And def facility_id_xref_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref_row', {"division": division, "store": store, "facility_id": facility}).dlt_facility_id_xref_row

    #Validate record was successfully inserted into one_ppc_dlt_facility_id_xref table
    Then match facility_id_xref_row.division_id == division
    And match facility_id_xref_row.store_id == store
    And match facility_id_xref_row.active_flag == activeFlag
    And match facility_id_xref_row.close_dt == "null"
    And match facility_id_xref_row.facility_id == facility
    * def actual_modified_ts = parser.parseDate(facility_id_xref_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match facility_id_xref_row.open_dt == "null"

    Given karate.log(payloads_array[2])
    * def activeFlag_2 = payloads_array[2].activeFlag
    * def facility = payloads_array[2].facilityID

    #Produce second REM_UPSERT message to update the created facility
    When karate.call('classpath:/com/krogerqa/oneppc/nonposh/rem/features/rem.feature', payloads_array[2])

    #Get row once again from one_ppc_dlt_facility_id_xref table
    And def facility_id_xref_row_2 = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref_row', {"division": division, "store": store, "facility_id": facility}).dlt_facility_id_xref_row

    #Validate record was successfully inserted into one_ppc_dlt_facility_id_xref table
    Then match facility_id_xref_row_2.division_id == division
    And match facility_id_xref_row_2.store_id == store
    And match facility_id_xref_row_2.active_flag == activeFlag_2
    And match facility_id_xref_row_2.close_dt == "null"
    And match facility_id_xref_row_2.facility_id == facility
    * def actual_modified_ts = parser.parseDate(facility_id_xref_row_2.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match facility_id_xref_row_2.open_dt == "null"

    #Cleaning out the existing data with division_id and store_id
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_dlt_facility_id_xref', {"division_id": division, "store_id": store})
