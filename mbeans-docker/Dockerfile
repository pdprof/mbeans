FROM open-liberty:26.0.0.5-full-java8-openj9

ARG VERSION=1.0
ARG REVISION=SNAPSHOT

USER root
RUN apt-get update
RUN apt-get install -y procps vim gdb net-tools
RUN mkdir -p /output/resources/db2 && mkdir -p /output/resources/mq \
    && chown -R 1001:0 /output/resources
ADD --chown=1001:0 https://repo1.maven.org/maven2/com/ibm/db2/jcc/12.1.5.0/jcc-12.1.5.0.jar /output/resources/db2/jcc.jar
ADD --chown=1001:0 https://repo1.maven.org/maven2/com/ibm/mq/wmq.jmsra/9.4.5.1/wmq.jmsra-9.4.5.1.rar /output/resources/mq/wmq.jmsra.rar
COPY --chown=1001:0 apps/datasource.ear /config/apps/
COPY --chown=1001:0 apps/jms.war /config/apps/
COPY --chown=1001:0 config/server.xml /config/
COPY --chown=1001:0 apps/mbeans.war /config/apps/

USER 1001
