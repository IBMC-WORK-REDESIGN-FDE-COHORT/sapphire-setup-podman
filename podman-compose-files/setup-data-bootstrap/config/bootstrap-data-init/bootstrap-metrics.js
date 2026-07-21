import http from 'k6/http';
import { check } from 'k6';

// Configuration from environment variables with defaults
const KEYCLOAK_URL = __ENV.KEYCLOAK_URL || 'http://localhost:8090/realms/saphhire-ui/protocol/openid-connect/token';
const API_URL = __ENV.API_URL || 'http://localhost:8000/v1/metrics/ingest';
const FILE_WRITER_URL = __ENV.FILE_WRITER_URL || 'http://localhost:3001/save';
const KEYCLOAK_CLIENT_ID = __ENV.KEYCLOAK_CLIENT_ID || 'ingestion-api';
const KEYCLOAK_CLIENT_SECRET = __ENV.KEYCLOAK_CLIENT_SECRET || '';

// Configuration for metric generation intervals
const INTERVALS = {
  heartrate: 30 * 60 * 1000, // 30 minutes in milliseconds
  activity: 60 * 60 * 1000,  // 1 hour in milliseconds
  bloodpressure: 24 * 60 * 60 * 1000, // 1 day in milliseconds
  sleep: 4 * 60 * 60 * 1000,         // 4 hours in milliseconds
  spo2: 12 * 60 * 60 * 1000,         // 12 hours in milliseconds (twice a day)
  glucose: 12 * 60 * 60 * 1000       // 12 hours in milliseconds (twice a day)
};

// Time period for bootstrap data (e.g., last 7 days)
const BOOTSTRAP_DAYS = 6;
const START_TIME = Date.now() - (BOOTSTRAP_DAYS * 24 * 60 * 60 * 1000);

// Maximum metrics per request
const MAX_METRICS_PER_REQUEST = 50;

// User configurations
const USERS = [
  {
    email: 'sarah.chen@sapphirewellness.com',
    password: 'sarah123',
    firstName: 'Sarah',
    lastName: 'Chen',
    deviceId: 'fitbit-scale-sc-001',
    deviceType: 'smart_scale',
    deviceManufacturer: 'Fitbit',
    deviceModel: 'Aria Air',
    baseSteps: 8000,
    activityLevel: 'moderate'
  },
  {
    email: 'marcus.johnson@sapphirewellness.com',
    password: 'marcus123',
    firstName: 'Marcus',
    lastName: 'Johnson',
    deviceId: 'apple-watch-mj-001',
    deviceType: 'smartwatch',
    deviceManufacturer: 'Apple',
    deviceModel: 'Apple Watch Series 9',
    baseSteps: 12000,
    activityLevel: 'high'
  },
  {
    email: 'elena.rodriguez@sapphirewellness.com',
    password: 'elena123',
    firstName: 'Elena',
    lastName: 'Rodriguez',
    deviceId: 'fitbit-charge-er-001',
    deviceType: 'fitness_tracker',
    deviceManufacturer: 'Fitbit',
    deviceModel: 'Charge 6',
    baseSteps: 6000,
    activityLevel: 'low'
  },
  {
    email: 'david.kim@sapphirewellness.com',
    password: 'david123',
    firstName: 'David',
    lastName: 'Kim',
    deviceId: 'omron-bp-dk-001',
    deviceType: 'blood_pressure_monitor',
    deviceManufacturer: 'Omron',
    deviceModel: 'Evolv',
    baseSteps: 5000,
    activityLevel: 'low'
  },
  {
    email: 'maya.patel@sapphirewellness.com',
    password: 'maya123',
    firstName: 'Maya',
    lastName: 'Patel',
    deviceId: 'garmin-watch-mp-001',
    deviceType: 'smartwatch',
    deviceManufacturer: 'Garmin',
    deviceModel: 'Venu 3',
    baseSteps: 9000,
    activityLevel: 'moderate'
  },
  {
    email: 'margaret.thompson@sapphirewellness.com',
    password: 'margaret123',
    firstName: 'Margaret',
    lastName: 'Thompson',
    deviceId: 'samsung-watch-mt-001',
    deviceType: 'smartwatch',
    deviceManufacturer: 'Samsung',
    deviceModel: 'Galaxy Watch 6',
    baseSteps: 4000,
    activityLevel: 'low'
  },
  {
    email: 'james.wilson@sapphirewellness.com',
    password: 'james123',
    firstName: 'James',
    lastName: 'Wilson',
    deviceId: 'xiaomi-band-jw-001',
    deviceType: 'fitness_tracker',
    deviceManufacturer: 'Xiaomi',
    deviceModel: 'Mi Band 8',
    baseSteps: 7500,
    activityLevel: 'moderate'
  },
  {
    email: 'lisa.anderson@sapphirewellness.com',
    password: 'lisa123',
    firstName: 'Lisa',
    lastName: 'Anderson',
    deviceId: 'withings-scale-la-001',
    deviceType: 'smart_scale',
    deviceManufacturer: 'Withings',
    deviceModel: 'Body+',
    baseSteps: 6500,
    activityLevel: 'moderate'
  }
];

// Helper function to convert milliseconds to nanoseconds
function msToNano(ms) {
  return ms * 1000000;
}

// Generate random value within range
function randomInRange(min, max) {
  return Math.floor(Math.random() * (max - min + 1)) + min;
}

// Generate heartrate metrics for a user
function generateHeartrateMetrics(user) {
  const metrics = [];
  const now = Date.now();
  
  // Adjust heart rate based on activity level
  const hrAdjustment = {
    'low': -5,
    'moderate': 0,
    'high': 5
  };
  const adjustment = hrAdjustment[user.activityLevel] || 0;
  
  for (let time = START_TIME; time <= now; time += INTERVALS.heartrate) {
    // Generate realistic heart rate values adjusted by activity level
    const baseRate = randomInRange(65 + adjustment, 95 + adjustment);
    
    metrics.push({
      name: "health.heartrate.bpm",
      description: "Continuous heart rate monitoring",
      unit: "beats/min",
      data: {
        data_points: [{
          attributes: {
            measurement_type: "continuous"
          },
          start_time_unix_nano: null,
          time_unix_nano: msToNano(time),
          value: baseRate
        }]
      }
    });
  }
  
  return metrics;
}

// Generate activity metrics for a user
function generateActivityMetrics(user) {
  const metrics = [];
  const now = Date.now();
  
  for (let time = START_TIME; time <= now; time += INTERVALS.activity) {
    // Use user's base steps with some variation
    const stepsPerHour = Math.floor(user.baseSteps / 16); // Assuming 16 active hours
    const steps = randomInRange(Math.floor(stepsPerHour * 0.5), Math.floor(stepsPerHour * 1.5));
    const distance = steps * 0.75; // Approximate distance in meters
    const calories = steps * 0.04; // Approximate calories
    
    metrics.push(
      {
        name: "health.activity.steps",
        description: "Step count in hourly window",
        unit: "steps",
        data: {
          data_points: [
            {
              attributes: {
                aggregation_window: "1h"
              },
              start_time_unix_nano: msToNano(time - INTERVALS.activity),
              time_unix_nano: msToNano(time),
              value: steps
            }
          ]
        }
      },
      {
        name: "health.activity.distance",
        description: "Distance traveled",
        unit: "m",
        data: {
          data_points: [
            {
              attributes: {
                aggregation_window: "1h"
              },
              start_time_unix_nano: msToNano(time - INTERVALS.activity),
              time_unix_nano: msToNano(time),
              value: distance
            }
          ]
        }
      },
      {
        name: "health.activity.calories",
        description: "Calories burned",
        unit: "kcal",
        data: {
          data_points: [
            {
              attributes: {
                aggregation_window: "1h"
              },
              start_time_unix_nano: msToNano(time - INTERVALS.activity),
              time_unix_nano: msToNano(time),
              value: calories
            }
          ]
        }
      }
    );
  }
  
  return metrics;
}

// Generate blood pressure metrics for a user
function generateBloodPressureMetrics(user) {
  const metrics = [];
  const now = Date.now();
  
  for (let time = START_TIME; time <= now; time += INTERVALS.bloodpressure) {
    // Slight variation based on activity level
    const systolic = randomInRange(110, 130);
    const diastolic = randomInRange(70, 85);
    const context = time % (24 * 60 * 60 * 1000) < (12 * 60 * 60 * 1000) ? "morning" : "evening";
    
    metrics.push(
      {
        name: "health.bloodpressure.systolic",
        description: "Systolic blood pressure",
        unit: "mm[Hg]",
        data: {
          data_points: [
            {
              attributes: {
                measurement_context: context
              },
              start_time_unix_nano: null,
              time_unix_nano: msToNano(time),
              value: systolic
            }
          ]
        }
      },
      {
        name: "health.bloodpressure.diastolic",
        description: "Diastolic blood pressure",
        unit: "mm[Hg]",
        data: {
          data_points: [
            {
              attributes: {
                measurement_context: context
              },
              start_time_unix_nano: null,
              time_unix_nano: msToNano(time),
              value: diastolic
            }
          ]
        }
      }
    );
  }
  
  return metrics;
}

// Generate sleep metrics for a user
function generateSleepMetrics(user) {
  const metrics = [];
  const now = Date.now();
  
  for (let time = START_TIME; time <= now; time += INTERVALS.sleep) {
    // Adjust sleep based on activity level
    const sleepHours = user.activityLevel === 'high' ? randomInRange(7, 9) : randomInRange(6, 8);
    const totalSleep = sleepHours * 3600; // Convert to seconds
    const deepSleep = Math.floor(totalSleep * 0.15); // ~15% deep sleep
    const lightSleep = Math.floor(totalSleep * 0.50); // ~50% light sleep
    const remSleep = Math.floor(totalSleep * 0.25); // ~25% REM sleep
    const awake = totalSleep - deepSleep - lightSleep - remSleep;
    const quality = randomInRange(65, 95);
    
    const startTime = time - (totalSleep * 1000);
    
    metrics.push(
      {
        name: "health.sleep.duration",
        description: "Total sleep duration",
        unit: "s",
        data: {
          data_points: [
            {
              attributes: {},
              start_time_unix_nano: msToNano(startTime),
              time_unix_nano: msToNano(time),
              value: totalSleep
            }
          ]
        }
      },
      {
        name: "health.sleep.stage.deep",
        description: "Deep sleep duration",
        unit: "s",
        data: {
          data_points: [
            {
              attributes: {},
              start_time_unix_nano: msToNano(startTime),
              time_unix_nano: msToNano(time),
              value: deepSleep
            }
          ]
        }
      },
      {
        name: "health.sleep.stage.light",
        description: "Light sleep duration",
        unit: "s",
        data: {
          data_points: [
            {
              attributes: {},
              start_time_unix_nano: msToNano(startTime),
              time_unix_nano: msToNano(time),
              value: lightSleep
            }
          ]
        }
      },
      {
        name: "health.sleep.stage.rem",
        description: "REM sleep duration",
        unit: "s",
        data: {
          data_points: [
            {
              attributes: {},
              start_time_unix_nano: msToNano(startTime),
              time_unix_nano: msToNano(time),
              value: remSleep
            }
          ]
        }
      },
      {
        name: "health.sleep.stage.awake",
        description: "Awake time during sleep",
        unit: "s",
        data: {
          data_points: [
            {
              attributes: {},
              start_time_unix_nano: msToNano(startTime),
              time_unix_nano: msToNano(time),
              value: awake
            }
          ]
        }
      },
      {
        name: "health.sleep.quality",
        description: "Sleep quality score",
        unit: "score",
        data: {
          data_points: [
            {
              attributes: {},
              start_time_unix_nano: msToNano(startTime),
              time_unix_nano: msToNano(time),
              value: quality
            }
          ]
        }
      }
    );
  }
  
  return metrics;
}

// Generate SpO2 metrics for a user
function generateSpo2Metrics(user) {
  const metrics = [];
  const now = Date.now();

  for (let time = START_TIME; time <= now; time += INTERVALS.spo2) {
    // Generate realistic blood oxygen saturation values (95-99%)
    metrics.push({
      name: "health.spo2.percentage",
      description: "Blood oxygen saturation",
      unit: "%",
      data: {
        data_points: [{
          attributes: {},
          start_time_unix_nano: null,
          time_unix_nano: msToNano(time),
          value: randomInRange(95, 99)
        }]
      }
    });
  }

  return metrics;
}

// Generate glucose metrics for a user
function generateGlucoseMetrics(user) {
  const metrics = [];
  const now = Date.now();

  for (let time = START_TIME; time <= now; time += INTERVALS.glucose) {
    // Determine session context: morning (AM) or evening (PM)
    const isMorning = time % (24 * 60 * 60 * 1000) < (12 * 60 * 60 * 1000);

    if (isMorning) {
      // Morning session: fasting + post-meal readings
      metrics.push(
        {
          name: "health.glucose.fasting",
          description: "Blood glucose - fasting",
          unit: "mg/dL",
          data: {
            data_points: [{
              attributes: {
                measurement_type: "fasting"
              },
              start_time_unix_nano: null,
              time_unix_nano: msToNano(time),
              value: randomInRange(70, 100)
            }]
          }
        },
        {
          name: "health.glucose.post_meal",
          description: "Blood glucose - post_meal",
          unit: "mg/dL",
          data: {
            data_points: [{
              attributes: {
                measurement_type: "post_meal"
              },
              start_time_unix_nano: null,
              time_unix_nano: msToNano(time),
              value: randomInRange(100, 140)
            }]
          }
        }
      );
    } else {
      // Evening session: post-meal reading only
      metrics.push({
        name: "health.glucose.post_meal",
        description: "Blood glucose - post_meal",
        unit: "mg/dL",
        data: {
          data_points: [{
            attributes: {
              measurement_type: "post_meal"
            },
            start_time_unix_nano: null,
            time_unix_nano: msToNano(time),
            value: randomInRange(100, 140)
          }]
        }
      });
    }
  }

  return metrics;
}

// Helper function to get Keycloak access token using client credentials grant
function getKeycloakToken() {
  console.log('Fetching Keycloak access token using client credentials...');
  
  if (!KEYCLOAK_CLIENT_SECRET) {
    console.error('❌ KEYCLOAK_CLIENT_SECRET is required for client credentials grant');
    return null;
  }
  
  const payload = {
    grant_type: 'client_credentials',
    client_id: KEYCLOAK_CLIENT_ID,
    client_secret: KEYCLOAK_CLIENT_SECRET,
  };
  
  const params = Object.keys(payload)
    .map(key => `${encodeURIComponent(key)}=${encodeURIComponent(payload[key])}`)
    .join('&');
  
  const response = http.post(KEYCLOAK_URL, params, {
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
  });
  
  if (response.status !== 200) {
    console.error(`❌ Failed to get Keycloak token. Status: ${response.status}`);
    console.error(`Response: ${response.body}`);
    return null;
  }
  
  const tokenData = JSON.parse(response.body);
  console.log('✓ Keycloak token obtained successfully');
  return tokenData.access_token;
}

// Helper function to batch metrics into chunks
function batchMetrics(metrics, maxPerBatch) {
  const batches = [];
  for (let i = 0; i < metrics.length; i += maxPerBatch) {
    batches.push(metrics.slice(i, i + maxPerBatch));
  }
  return batches;
}

// Helper function to create request payload for a user
function createRequestPayload(metrics, requestIdPrefix, user) {
  return {
    request_id: `${requestIdPrefix}-${Date.now()}`,
    resource: {
      attributes: {
        device_id: user.deviceId,
        device_type: user.deviceType,
        device_manufacturer: user.deviceManufacturer,
        device_model: user.deviceModel,
        user_id: user.email,
        app_version: "2.1.0"
      }
    },
    scope: {
      name: "health.metrics.collector",
      version: "1.0.0"
    },
    metrics: metrics
  };
}

// Helper function to save JSON to file via file-writer-server
function saveJsonToFile(filename, content) {
  const payload = {
    filename: filename,
    content: content
  };
  
  const response = http.post(FILE_WRITER_URL, JSON.stringify(payload), {
    headers: { 'Content-Type': 'application/json' },
  });
  
  return response;
}

// Helper function to send batched requests to API for a user
function sendBatchedRequests(metricType, allMetrics, authHeaders, user) {
  const batches = batchMetrics(allMetrics, MAX_METRICS_PER_REQUEST);
  console.log(`   Splitting into ${batches.length} batch(es) of max ${MAX_METRICS_PER_REQUEST} metrics each`);
  
  let successCount = 0;
  let failCount = 0;
  
  batches.forEach((batch, index) => {
    const payload = createRequestPayload(batch, `req-${metricType}-batch-${index + 1}`, user);
    
    console.log(`   Batch ${index + 1}/${batches.length}: Sending ${batch.length} metrics...`);
    const response = http.post(API_URL, JSON.stringify(payload), {
      headers: authHeaders,
    });
    
    if (response.status === 200 || response.status === 201 || response.status === 202) {
      successCount++;
      console.log(`   ✓ Batch ${index + 1} sent successfully (status: ${response.status})`);
    } else {
      failCount++;
      console.error(`   ✗ Batch ${index + 1} failed (status: ${response.status})`);
      console.error(`   Error: ${response.body}`);
    }
  });
  
  console.log(`   Summary: ${successCount} successful, ${failCount} failed`);
  return { successCount, failCount, totalBatches: batches.length };
}

// K6 options - run once and exit
export const options = {
  iterations: 1,
  vus: 1,
};

// Main test function
export default function() {
  console.log('='.repeat(60));
  console.log('Starting bootstrap data generation...');
  console.log(`Generating data for the last ${BOOTSTRAP_DAYS} days`);
  console.log('='.repeat(60));
  console.log(`\n📍 Configuration:`);
  console.log(`   API URL: ${API_URL}`);
  console.log(`   Keycloak URL: ${KEYCLOAK_URL}`);
  console.log(`   Client ID: ${KEYCLOAK_CLIENT_ID}`);
  console.log(`   Client Secret: ${KEYCLOAK_CLIENT_SECRET ? '***' + KEYCLOAK_CLIENT_SECRET.slice(-4) : 'NOT SET'}`);
  console.log(`   File Writer URL: ${FILE_WRITER_URL}`);
  
  // Get Keycloak access token
  const accessToken = getKeycloakToken();
  if (!accessToken) {
    console.error('\n❌ Failed to obtain Keycloak token. Exiting...');
    console.error('💡 Make sure to run with environment variables:');
    console.error('   ./run-bootstrap.sh');
    console.error('   OR');
    console.error('   k6 run -e KEYCLOAK_CLIENT_SECRET=your-secret bootstrap-metrics.js');
    return;
  }
  
  console.log(`\n🔑 Token obtained (length: ${accessToken.length} chars)`);
  
  const authHeaders = {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${accessToken}`
  };
  
  console.log(`\n👥 Generating data for ${USERS.length} users...`);
  
  // Loop through each user
  USERS.forEach((user, userIndex) => {
    console.log('\n' + '='.repeat(60));
    console.log(`USER ${userIndex + 1}/${USERS.length}: ${user.firstName} ${user.lastName} (${user.email})`);
    console.log(`Device: ${user.deviceManufacturer} ${user.deviceModel}`);
    console.log(`Activity Level: ${user.activityLevel}, Base Steps: ${user.baseSteps}`);
    console.log('='.repeat(60));
    
    // Generate and send heartrate data
    console.log('\n1. Generating heartrate data (every 30 minutes)...');
    const heartrateMetrics = generateHeartrateMetrics(user);
    console.log(`   Generated ${heartrateMetrics.length} heartrate metrics`);
    
    // Save all metrics to file for reference
    const heartratePayload = createRequestPayload(heartrateMetrics, 'req-heartrate-all', user);
    let fileResponse = saveJsonToFile(`heartrate-${user.deviceId}.json`, heartratePayload);
    check(fileResponse, {
      'heartrate JSON saved to file': (r) => r.status === 200,
    });
    console.log(`   File saved: heartrate-${user.deviceId}.json (status: ${fileResponse.status})`);
    
    // Send to API in batches
    sendBatchedRequests('heartrate', heartrateMetrics, authHeaders, user);
    
    // Generate and send activity data
    console.log('\n2. Generating activity data (every hour)...');
    const activityMetrics = generateActivityMetrics(user);
    console.log(`   Generated ${activityMetrics.length} activity metrics`);
    
    // Save all metrics to file for reference
    const activityPayload = createRequestPayload(activityMetrics, 'req-activity-all', user);
    fileResponse = saveJsonToFile(`activity-${user.deviceId}.json`, activityPayload);
    check(fileResponse, {
      'activity JSON saved to file': (r) => r.status === 200,
    });
    console.log(`   File saved: activity-${user.deviceId}.json (status: ${fileResponse.status})`);
    
    // Send to API in batches
    sendBatchedRequests('activity', activityMetrics, authHeaders, user);
    
    // Generate and send blood pressure data
    console.log('\n3. Generating blood pressure data (every day)...');
    const bpMetrics = generateBloodPressureMetrics(user);
    console.log(`   Generated ${bpMetrics.length} blood pressure metrics`);
    
    // Save all metrics to file for reference
    const bpPayload = createRequestPayload(bpMetrics, 'req-bloodpressure-all', user);
    fileResponse = saveJsonToFile(`bloodpressure-${user.deviceId}.json`, bpPayload);
    check(fileResponse, {
      'blood pressure JSON saved to file': (r) => r.status === 200,
    });
    console.log(`   File saved: bloodpressure-${user.deviceId}.json (status: ${fileResponse.status})`);
    
    // Send to API in batches
    sendBatchedRequests('bloodpressure', bpMetrics, authHeaders, user);
    
    // Generate and send sleep data
    console.log('\n4. Generating sleep data (every 4 hours)...');
    const sleepMetrics = generateSleepMetrics(user);
    console.log(`   Generated ${sleepMetrics.length} sleep metrics`);
    
    // Save all metrics to file for reference
    const sleepPayload = createRequestPayload(sleepMetrics, 'req-sleep-all', user);
    fileResponse = saveJsonToFile(`sleep-${user.deviceId}.json`, sleepPayload);
    check(fileResponse, {
      'sleep JSON saved to file': (r) => r.status === 200,
    });
    console.log(`   File saved: sleep-${user.deviceId}.json (status: ${fileResponse.status})`);
    
    // Send to API in batches
    sendBatchedRequests('sleep', sleepMetrics, authHeaders, user);

    // Generate and send SpO2 data
    console.log('\n5. Generating SpO2 data (every 12 hours)...');
    const spo2Metrics = generateSpo2Metrics(user);
    console.log(`   Generated ${spo2Metrics.length} SpO2 metrics`);

    // Save all metrics to file for reference
    const spo2Payload = createRequestPayload(spo2Metrics, 'req-spo2-all', user);
    fileResponse = saveJsonToFile(`spo2-${user.deviceId}.json`, spo2Payload);
    check(fileResponse, {
      'spo2 JSON saved to file': (r) => r.status === 200,
    });
    console.log(`   File saved: spo2-${user.deviceId}.json (status: ${fileResponse.status})`);

    // Send to API in batches
    sendBatchedRequests('spo2', spo2Metrics, authHeaders, user);

    // Generate and send glucose data
    console.log('\n6. Generating glucose data (every 12 hours)...');
    const glucoseMetrics = generateGlucoseMetrics(user);
    console.log(`   Generated ${glucoseMetrics.length} glucose metrics`);

    // Save all metrics to file for reference
    const glucosePayload = createRequestPayload(glucoseMetrics, 'req-glucose-all', user);
    fileResponse = saveJsonToFile(`glucose-${user.deviceId}.json`, glucosePayload);
    check(fileResponse, {
      'glucose JSON saved to file': (r) => r.status === 200,
    });
    console.log(`   File saved: glucose-${user.deviceId}.json (status: ${fileResponse.status})`);

    // Send to API in batches
    sendBatchedRequests('glucose', glucoseMetrics, authHeaders, user);

    console.log(`\n✅ Completed data generation for ${user.firstName} ${user.lastName}`);
  });
  
  console.log('\n' + '='.repeat(60));
  console.log('✅ Bootstrap data generation completed for all users!');
  console.log(`📁 JSON files saved to: request-jsons/`);
  console.log(`👥 Total users processed: ${USERS.length}`);
  console.log('='.repeat(60));
}

// Made with Bob
