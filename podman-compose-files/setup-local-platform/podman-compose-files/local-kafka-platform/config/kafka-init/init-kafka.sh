#!/bin/bash

set -e

echo "=========================================="
echo "Kafka Initialization Script"
echo "=========================================="

KAFKA_BROKER="kafka:29092"
SCHEMA_REGISTRY="http://schema-registry:8081"
TOPICS_CONFIG="/config/topics.json"
SCHEMAS_DIR="/config/schemas"

# Wait for Kafka to be ready
echo "Waiting for Kafka to be ready..."
sleep 10

# Function to parse JSON without jq (using Python)
parse_json() {
    python3 -c "
import json
import sys

with open('$TOPICS_CONFIG', 'r') as f:
    topics = json.load(f)
    for topic in topics:
        print(f\"{topic['name']}|{topic['partitions']}|{topic['replication_factor']}\", end='')
        configs = topic.get('config', {})
        for key, value in configs.items():
            print(f\"|{key}={value}\", end='')
        print()
"
}

# Function to create topics from JSON config
create_topics() {
    echo ""
    echo "Creating Kafka topics from configuration..."
    
    # Parse topics configuration
    while IFS='|' read -r name partitions replication configs; do
        if [ -z "$name" ]; then
            continue
        fi
        
        echo "Creating topic: $name (partitions: $partitions, replication: $replication)"
        
        # Build config arguments
        config_args=""
        if [ ! -z "$configs" ]; then
            IFS='|' read -ra CONFIG_ARRAY <<< "$configs"
            for config in "${CONFIG_ARRAY[@]}"; do
                if [ ! -z "$config" ]; then
                    config_args="$config_args --config $config"
                fi
            done
        fi
        
        # Create topic
        kafka-topics --bootstrap-server $KAFKA_BROKER \
            --create --if-not-exists \
            --topic $name \
            --partitions $partitions \
            --replication-factor $replication \
            $config_args
        
        echo " Topic '$name' created successfully"
    done < <(parse_json)
}

# Function to escape JSON string
escape_json() {
    python3 -c "import json; import sys; print(json.dumps(sys.stdin.read()))"
}

# Function to register schemas
register_schemas() {
    echo ""
    echo "Registering schemas with Schema Registry..."
    
    for schema_file in $SCHEMAS_DIR/*.avsc; do
        if [ -f "$schema_file" ]; then
            filename=$(basename "$schema_file" .avsc)
            subject="${filename}-value"
            
            echo "Registering schema for subject: $subject"
            
            # Read and escape schema content
            schema_content=$(cat "$schema_file" | escape_json)
            
            # Register schema
            response=$(curl -s -X POST \
                -H "Content-Type: application/vnd.schemaregistry.v1+json" \
                --data "{\"schema\": $schema_content}" \
                "$SCHEMA_REGISTRY/subjects/$subject/versions")
            
            # Check if registration was successful
            if echo "$response" | grep -q '"id"'; then
                schema_id=$(echo "$response" | python3 -c "import json,sys; print(json.load(sys.stdin).get('id', 'unknown'))")
                echo "Schema registered successfully with ID: $schema_id"
            else
                echo "Failed to register schema: $response"
            fi
        fi
    done
}

# Function to verify setup
verify_setup() {
    echo ""
    echo "=========================================="
    echo "Verification"
    echo "=========================================="
    
    echo ""
    echo "Kafka Topics:"
    kafka-topics --bootstrap-server $KAFKA_BROKER --list
    
    echo ""
    echo "Registered Schema Subjects:"
    curl -s "$SCHEMA_REGISTRY/subjects"
    
    echo ""
    echo "Topic Details:"
    topics=$(kafka-topics --bootstrap-server $KAFKA_BROKER --list)
    for topic in $topics; do
        echo ""
        echo "Topic: $topic"
        kafka-topics --bootstrap-server $KAFKA_BROKER --describe --topic $topic
    done
}

# Main execution
main() {
    create_topics
    register_schemas
    verify_setup
    
    echo ""
    echo "=========================================="
    echo "Kafka initialization completed successfully!"
    echo "=========================================="
}

main

# Made with Bob
