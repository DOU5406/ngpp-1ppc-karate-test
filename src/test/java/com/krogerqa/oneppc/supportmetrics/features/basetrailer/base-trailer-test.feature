Feature: Base Trailer API
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host_onPrem, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )


  @regression
  Scenario Outline: <scenario>
    Given def a = testUtility.getFileArray(<fileName>);
    When karate.call('classpath:com/krogerqa/oneppc/supportmetrics/features/baseTrailer/base-trailer-api-onPrem.feature@positive_call',  { read: <fileName> , filename: <fileName>, contentType: 'multipart/form-data' })
    Then def baseTrailerTable = cassandra_utility.query(cassandra_session, "select * from one_ppc_base_trailer_lkp;")

    And def baseItemsIdActual = karate.jsonPath(baseTrailerTable,"$..base_item_id")
    And def baseItemsIdExpected = karate.jsonPath(a,"$..base_item_id")
    And assert baseItemsIdActual.length == <rows>

    * def trailerItemsIdActual = karate.jsonPath(baseTrailerTable,"$..trailer_item_id")
    * def trailerIdExpected = karate.jsonPath(a,"$..trailer_item_id")

    And  match baseItemsIdExpected contains only baseItemsIdActual
    And match trailerIdExpected contains only trailerIdExpected
    And assert trailerItemsIdActual.length == <rows>


    Examples:
      |scenario                                                                              | fileName                | rows  |
      |Validate Table gets updated with 1 rows file                                          | 'testFileOneRow.dat'    |  1    |
      |Validate Table gets updated with 5 rows file                                          | 'testFileFiveRows.dat'  |  5    |
      |Validate Table gets updated with 10 rows file, BaseItemId with multiple TrailerItemId | 'testFileTenRows.dat'   |  10   |
      |Validate Table gets updated with 50 rows file                                         | 'testFileFiftyRows.dat' |  50   |
      |Validate Table gets updated with 200 rows file                                        | 'testFile200.dat'       |  200  |



  @regression
  Scenario Outline: <scenario>
    Given def a = testUtility.getFileArray(<fileName>);
    When def response = karate.call('classpath:com/krogerqa/oneppc/supportmetrics/features/baseTrailer/base-trailer-api-onPrem.feature@negative_call',  { read: <fileName> , filename: <fileName>, contentType: 'multipart/form-data' })



    Examples:
      |scenario                                             | fileName                 |
      |Validate API throws error for not valid timeFormat   | 'testFileNegative.dat'   |
      |Validate API throws error for Empty File             | 'testFileEmpty.dat'      |