USE ROLE ACCOUNTADMIN;

CREATE ROLE IF NOT EXISTS awair_loader;

--permissions
GRANT USAGE ON WAREHOUSE awair_wh TO ROLE awair_loader;
GRANT USAGE ON DATABASE awair TO ROLE awair_loader;
GRANT USAGE ON SCHEMA awair.raw TO ROLE awair_loader;
GRANT READ, WRITE ON STAGE awair.raw.landing TO ROLE awair_loader;
GRANT SELECT, INSERT ON TABLE awair.raw.readings TO ROLE awair_loader;

CREATE USER IF NOT EXISTS awair_bot--will be used to connect to snowflake
  TYPE = SERVICE
  DEFAULT_ROLE = awair_loader
  RSA_PUBLIC_KEY = 'MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAvARnUZthRHC4kpQNhhi9
ltH87W/DQ2IXSLEHvzAi/2Z46tZYOsWKg3g4AAzlrc91Tem9IROVcCMH8hEETP7E
SBwPTbLTGFI3XzWHXsCkn+obT7o9uVZcjKZM7zUXmnDr45PRgt21KDSfzYU5ELzx
GRdyPf6r/y7r2U/r1ntMDvRqWPInP68siVl59Gd/tmQQG6ziEmDdko+nqV2/MhyM
2SYcbgyRWa58g24UGh/VK7a4tYWM0u271tiE71hysrfKUHbncVLMFUiIycTv9rEF
49wAcQCw0vK2NRQporsXngpTDiKXWPqz4eqQ9XSYdkVjxr1yNSyaKq+38qk7Q2E5
+QIDAQAB';

GRANT ROLE awair_loader TO USER awair_bot;