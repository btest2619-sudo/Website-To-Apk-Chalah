# 1. Node.js සහ Java සහිත Base Image එකක් පාවිච්චි කිරීම
FROM node:18-bullseye

# 2. අවශ්‍ය Tools ඉන්ස්ටෝල් කිරීම
RUN apt-get update && apt-get install -y \
    openjdk-11-jdk \
    wget \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# 3. Android SDK සෙට් කිරීම
ENV ANDROID_SDK_ROOT /opt/android-sdk
RUN mkdir -p ${ANDROID_SDK_ROOT}/cmdline-tools && \
    wget https://dl.google.com/android/repository/commandlinetools-linux-9477386_latest.zip -O /tmp/tools.zip && \
    unzip /tmp/tools.zip -d ${ANDROID_SDK_ROOT}/cmdline-tools && \
    mv ${ANDROID_SDK_ROOT}/cmdline-tools/cmdline-tools ${ANDROID_SDK_ROOT}/cmdline-tools/latest && \
    rm /tmp/tools.zip

# 4. Environment Variables සෙට් කිරීම
ENV PATH ${PATH}:${ANDROID_SDK_ROOT}/cmdline-tools/latest/bin:${ANDROID_SDK_ROOT}/platform-tools

# 5. SDK Licenses Accept කිරීම
RUN yes | ${ANDROID_SDK_ROOT}/cmdline-tools/latest/bin/sdkmanager --sdk_root=${ANDROID_SDK_ROOT} "platform-tools" "platforms;android-33" "build-tools;33.0.0"

# 6. Working Directory එක සැකසීම
WORKDIR /app

# 7. Project Files කොපි කිරීම
COPY package*.json ./
RUN npm install

COPY . .

# 8. සර්වර් එක ස්ටාර්ට් කිරීම
EXPOSE 3000
CMD ["node", "server.js"]
