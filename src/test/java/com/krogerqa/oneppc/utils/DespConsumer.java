package com.krogerqa.oneppc.utils;

import org.apache.avro.specific.SpecificRecord;
import org.apache.commons.lang3.RandomStringUtils;
import org.apache.kafka.clients.consumer.ConsumerRecords;
import org.apache.kafka.clients.consumer.KafkaConsumer;
import org.apache.kafka.common.KafkaException;
import org.apache.kafka.common.TopicPartition;
import org.apache.kafka.common.errors.InterruptException;
import org.apache.kafka.common.errors.SerializationException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.time.Duration;
import java.util.*;

public class DespConsumer extends Thread {

    private static Logger log = LoggerFactory.getLogger(DespConsumer.class);
    private static final List<String> TOPICS = Arrays.asList("merchandising-price-delivery");
    private static final long CONSUMER_POLL_TIMEOUT = 1000;
    private KafkaConsumer<String, SpecificRecord> consumer = null;
    private List<String> consumerRecordList = new ArrayList<>();
    boolean runFlag = true;


    public DespConsumer() {
        try {
            Properties prop = getConsumerProperties();

            this.consumer = new KafkaConsumer(prop);
            this.consumer.subscribe(TOPICS);
            log.debug("Consumer prop: {}", new ArrayList<>(prop.entrySet()));
            consumer.listTopics();
            poll();
            log.info("Test Consumer initiated successfully.");
        } catch(KafkaException | IllegalArgumentException | IllegalStateException | ArithmeticException e) {
            log.error("Test Consumer is not set successfully. {}", e.getMessage());
        }
    }

    @Override
    public void run() {
        try {
            while (!Thread.currentThread().isInterrupted() && runFlag) {
                poll();
            }
            if (consumer != null) {
                consumer.close();
                log.info("Test Consumer closed successfully.");
            }
        } catch (InterruptException e) {
            log.info("Consumer thread interrupted successfully.");
        } catch (Exception e) {
            log.error("Error in consumer thread. {}", e.getMessage());
        }
    }

    /**
     * Closes the consumer instance
     */
    public void close() {
        runFlag = false;
    }

    /**
     * Polls messages from consumer and store in List
     */
    private void poll() {
        try {
            ConsumerRecords<String, SpecificRecord> consumerRecords;

            consumerRecords = this.consumer.poll(Duration.ofMillis(CONSUMER_POLL_TIMEOUT));
            if (!consumerRecords.isEmpty()) {
                consumerRecords.forEach(record -> consumerRecordList.add(record.value().toString()));
            }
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
     * Fetches the latest message in Kafka topic based on upc value
     *
     * @param args
     * @return
     */
    public String getMessages(String... args) {
        int retry = 0;
        Optional<String> message;
        do {
            if (retry > 0) {
                TestUtility.sleep(1);
            }
            message = consumerRecordList.stream()
                    .filter(payload -> {
                        for (String value : args) {
                            if (!payload.contains(value)) {
                                return false;
                            }
                        }
                        return true;
                    }).findFirst();
        } while (message.isEmpty() && retry ++ < 3);
        return message.orElse(null);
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

