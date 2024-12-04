Feature: posh consumer
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')
    * def desp_consumer = karate.get('desp_consumer')


  @smoke @regression1
  Scenario: upsert_price_info and delete_price_info events for item on regular retail
      #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info.json')
    * set upsert_price_info_payload.upc = "9988774593001"
    * set upsert_price_info_payload.labelCode = 'R018'
    * set upsert_price_info_payload.regularPrice = '22.95'
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referenceNFor = 5

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    * print effective_date

      #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

      #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    * json messages = desp_consumer.getMessages(upc)
    * print messages
    * json message = karate.filter(messages, msg => msg.division == div)[0]
    * match message.upc == upc