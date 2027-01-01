set -ex

if ! command -v tesseract >/dev/null 2>&1; then
  echo "Tesseract OCR is required; install it with: sudo apt-get install tesseract-ocr" >&2
  exit 1
fi

JAR_PATH=target/out/jvm/scala-3.9.0/librecaptcha/LibreCaptcha.jar

launch_java() {
  java -jar "$JAR_PATH" &
  JAVA_PID=$!
  sleep 4

  if ! kill -0 "$JAVA_PID" 2>/dev/null; then
    wait "$JAVA_PID"
    status=$?
    if [ "$status" -eq 0 ]; then
      status=1
    fi
    echo "Failed to launch $JAR_PATH" >&2
    exit "$status"
  fi
}

python3 -m venv testEnv
source ./testEnv/bin/activate
pip install locust
mkdir -p data/
launch_java

locust --only-summary --headless -u 300 -r 100 --run-time 4m --stop-timeout 30 -f tests/locustfile.py
status=$?

if [ $status != 0 ]; then
  exit $status
fi

kill $JAVA_PID
sleep 4

echo Run functional test
cp data/config.json data/config.json.bak
cp tests/debug-config.json data/config.json

launch_java

locust --only-summary --headless -u 1 -r 1 --run-time 1m --stop-timeout 30 -f tests/locustfile-functional.py
status=$?
mv data/config.json.bak data/config.json

kill $JAVA_PID
exit $status
