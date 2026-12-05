# Levantamiento de docker
FROM node:22-bookworm-slim

# Python para generar los PDF 
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 python3-pip \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt ./
RUN pip3 install --no-cache-dir --break-system-packages -r requirements.txt

# Dependencias de producción 
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY src ./src

ENV PYTHON=python3
EXPOSE 3000
CMD ["node", "src/app.js"]
