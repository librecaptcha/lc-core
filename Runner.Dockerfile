FROM eclipse-temurin:17-jre-jammy  AS base-core
ENV JAVA_HOME="/usr/lib/jvm/default-jvm/"
RUN apt update && apt install -y fonts-dejavu
ENV PATH=$PATH:${JAVA_HOME}/bin


FROM base-core
RUN mkdir /lc-core
COPY target/out/jvm/scala-3.9.0/librecaptcha/LibreCaptcha.jar /lc-core
WORKDIR /lc-core
RUN mkdir data/

EXPOSE 8888

CMD [ "java", "-jar", "LibreCaptcha.jar" ]
