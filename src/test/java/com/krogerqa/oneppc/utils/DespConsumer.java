package com.krogerqa.oneppc.utils;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import org.apache.avro.AvroRuntimeException;
import org.apache.avro.specific.SpecificRecord;
import org.apache.commons.lang3.RandomStringUtils;
import org.apache.kafka.clients.consumer.ConsumerRecord;
import org.apache.kafka.clients.consumer.ConsumerRecords;
import org.apache.kafka.clients.consumer.KafkaConsumer;
import org.apache.kafka.common.KafkaException;
import org.apache.kafka.common.TopicPartition;
import org.apache.kafka.common.errors.SerializationException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.time.Duration;
import java.util.*;
import java.util.stream.Collectors;

public class DespConsumer {

    private static Logger log = LoggerFactory.getLogger(DespConsumer.class);
    private static final List<String> TOPICS = Arrays.asList("merchandising-price-delivery");
    private static final long CONSUMER_POLL_TIMEOUT = 60000;
    private KafkaConsumer<String, SpecificRecord> consumer = null;
    private List<ConsumerRecord<String, SpecificRecord>> consumerRecordList = new ArrayList<>();


    public DespConsumer() {
        try {
            Properties prop = getConsumerProperties();

            this.consumer = new KafkaConsumer(prop);
            this.consumer.subscribe(TOPICS);
            log.debug("Consumer prop: {}", new ArrayList<>(prop.entrySet()));
            consumer.listTopics();
            log.info("Test Consumer initiated successfully.");
            poll();
        } catch(KafkaException | IllegalArgumentException | IllegalStateException | ArithmeticException e) {
            log.error("Test Consumer is not set successfully. {}", e.getMessage());
        }
    }

    /**
     * Closes the consumer instance
     */
    public void close() {
        if (consumer != null) {
            consumer.close();
        }
    }

    /**
     * Polls messages from consumer and store in List
     */
    private void poll() {
        try {
            ConsumerRecords<String, SpecificRecord> consumerRecords;

            consumerRecords = this.consumer.poll(Duration.ofMillis(CONSUMER_POLL_TIMEOUT));
            consumerRecords.forEach(this.consumerRecordList::add);
            this.consumer.commitSync();
            log.debug("Polling messages from test Consumer. Consumed records: {}", consumerRecords.count());
        } catch (SerializationException e) {
            seek(e.getMessage());
        }
    }

    private void seek(String exceptionMsg) {
        String[] partitionNOffset = exceptionMsg
                .replaceAll("^.+partition ", "")
                .replaceAll("\\. If.+$", "")
                .split(" at offset ");
        int offset = Integer.parseInt(partitionNOffset[1]);
        int partition = Integer.parseInt(partitionNOffset[0].replaceAll("^.+-", ""));
        String topic = partitionNOffset[0].replaceAll("-\\d+", "");

        consumer.seek(new TopicPartition(topic, partition), offset + 1);

        log.warn("Warning: Consumer seeking by error while polling messages from test consumer. {}", exceptionMsg);
    }

    /**
     * Gets Topic messages stored in list
     * @return
     */
    private List<ConsumerRecord<String, SpecificRecord>> getConsumerRecordList() {
        poll();
        return consumerRecordList.stream()
                .filter(t -> t.topic().equals(TOPICS.get(0)))
                .sorted(Comparator.comparing(ConsumerRecord<String, SpecificRecord>::timestamp).reversed())
                .collect(Collectors.toList());
    }


    /**
     * Removes message with given offset from the list of messages
     * @param offset
     */
    private void purgeConsumerRecordsByOffset(long offset) {
        consumerRecordList.removeIf(t -> t.offset() == offset);
    }

    /**
     * Fetches the latest message in Kafka topic based on upc value
     *
     * @param upc
     * @return
     */
    public String getMessages(String upc) {
        List<ConsumerRecord<String, SpecificRecord>> removePayloads = new ArrayList<>();;
        List<String> payloads = new ArrayList<>();
        int retry = 0;

        do {
            if (retry > 0) {
                TestUtility.sleep(1);
                getConsumerRecordList();
            }

            for (ConsumerRecord<String, SpecificRecord> record : consumerRecordList) {
                String key = record.key().split("-")[1];
                if (key.equals(upc)) {
                    //UPC found then remove from collection of message captured from consumer
                    removePayloads.add(record);
                    log.info("KAFKA message found {}", record.key());
                    try {
                        payloads.add(record.value().toString());
                    } catch(AvroRuntimeException e) {
                        log.warn("KAFKA message exception: {}", e.getMessage());
                    }
                }
            }
        } while(payloads.isEmpty() && retry ++ < 3);

        log.warn("KAFKA message to remove: {}", removePayloads.toArray());
        removePayloads.forEach(p -> purgeConsumerRecordsByOffset(p.offset()));
        return !payloads.isEmpty() ? convertIntoJson(payloads) : null;
    }

    /**
     * Converts strings to JsonArray
     * @param payloads
     */
    private String convertIntoJson(List<String> payloads) {
        Gson gson = new Gson();
        JsonArray jsonArray = new JsonArray();
        for (String jsonString : payloads) {
            JsonObject jsonObject = gson.fromJson(jsonString, JsonObject.class);
            jsonArray.add(jsonObject);
        }
        return gson.toJson(jsonArray);
    }

    /**
     * Read Kafka consumer properties from given environment properties file
     * @return
     */
    private Properties getConsumerProperties() {
        Properties props = new Properties();
        String topic = TOPICS.get(0);
        String generatedString = RandomStringUtils.random(10, true, true);
        String schemaRegistryPwd = System.getProperty("schemaRegistryPwd");

        props.put("security.protocol", "SASL_SSL");
        props.put("sasl.mechanism", "OAUTHBEARER");
        props.put("sasl.jaas.config", "org.apache.kafka.common.security.oauthbearer.OAuthBearerLoginModule required;");
        props.put("sasl.login.callback.handler.class", "com.krogerqa.kafka.CustomAuthenticateCallbackHandler");

        props.put("bootstrap.servers", "krogermerchandising-stage.servicebus.windows.net:9093");
        props.put("schema.registry.url", "https://desp-schema-registry-nonprod.internal.kroger.com:8443/stage");
        props.put("basic.auth.credentials.source", "USER_INFO");
        props.put("basic.auth.user.info", schemaRegistryPwd);

        props.put("key.deserializer", "org.apache.kafka.common.serialization.StringDeserializer");
        props.put("value.deserializer", "io.confluent.kafka.serializers.KafkaAvroDeserializer");
        props.put("specific.value.deserializer", true);

        props.put("key.converter", "io.confluent.connect.avro.AvroConverter");
        props.put("value.converter", "io.confluent.connect.avro.AvroConverter");
        props.put("key.converter.enhanced.avro.schema.support", true);
        props.put("specific.avro.reader", true);

        props.put("auto.offset.reset", "latest");
        props.put("reset.offset.on.start", true);
        props.put("group.id", topic + "-karate-" + generatedString);
        props.put("zookeeper.session.timeout.ms", "2000");
        props.put("ssl.endpoint.identification.algorithm", "");

        return props;
    }
}

