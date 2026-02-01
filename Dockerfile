# GrypeFix Demo: Deliberately Vulnerable Image
# RHEL8 + Java 17 base with intentionally old Java libraries for Grype testing.

FROM registry.access.redhat.com/ubi8/openjdk-17:latest

USER root

# Install curl only to fetch demo artifacts (no OS update on purpose).
RUN microdnf update -y && microdnf install -y curl && microdnf clean all

# Drop intentionally vulnerable Java libraries for scan testing.
RUN mkdir -p /opt/app/lib \
 && curl -L -o /opt/app/lib/log4j-core-2.17.2.jar \
    https://repo1.maven.org/maven2/org/apache/logging/log4j/log4j-core/2.17.2/log4j-core-2.17.2.jar \
 && curl -L -o /opt/app/lib/log4j-api-2.17.2.jar \
    https://repo1.maven.org/maven2/org/apache/logging/log4j/log4j-api/2.17.2/log4j-api-2.17.2.jar \
 && curl -L -o /opt/app/lib/commons-collections-3.2.2.jar \
    https://repo1.maven.org/maven2/commons-collections/commons-collections/3.2.2/commons-collections-3.2.2.jar \
 && curl -L -o /opt/app/lib/jackson-databind-2.15.4.jar \
    https://repo1.maven.org/maven2/com/fasterxml/jackson/core/jackson-databind/2.15.4/jackson-databind-2.15.4.jar

# No app required for scanning; keep image minimal.
CMD ["java", "-version"]

