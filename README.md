# Container Design and Deployment – CA2

## Project Overview

This project investigates containerised deployment, multi-container architecture and orchestration using Docker Compose and Kubernetes.

The application consists of two Spring Boot microservices:

- **Product Service** – Manages product information and applies coupon discounts.
- **Coupon Service** – Manages coupon information and provides discount details to the Product Service.
- **MySQL** – Provides persistent storage for both services, using separate databases.

The project evaluates container deployment in terms of repeatability, scalability, resilience and safe application updates.

## Architecture

The application uses the following components:

| Component | Description | Port |
|---|---|---|
| Product Service | Product management and coupon integration | 9090 |
| Coupon Service | Coupon management | 9091 |
| MySQL | Persistent database storage | 3306 |

The Product Service communicates with the Coupon Service over the internal container network. Both services connect to MySQL, which maintains separate databases for product and coupon data.

## Technologies Used

- Java 17
- Spring Boot
- Maven
- Docker
- Docker Compose
- Kubernetes
- Minikube
- MySQL 8.4
- Linux Mint

## Project Structure

```text
CA2/
├── couponservice/
│   ├── src/
│   ├── Dockerfile
│   └── pom.xml
├── productservice/
│   ├── src/
│   ├── Dockerfile
│   └── pom.xml
├── kubernetes/
│   ├── couponservice.yaml
│   ├── mysql-config.yaml
│   ├── mysql-init.yaml
│   ├── mysql.yaml
│   └── productservice.yaml
├── mysql/
│   └── init/
│       └── 01-create-databases.sql
├── report/
├── compose.yaml
├── .env
└── .gitignore
```

The Kubernetes MySQL Secret manifest is stored locally but excluded from version control to protect database credentials.

## Docker Compose Deployment

Docker Compose provides the baseline multi-container deployment.

The Compose configuration starts:

- MySQL with a named persistent volume.
- Coupon Service.
- Product Service.

### Configuration

Create a `.env` file in the project root containing the database credentials:

```env
MYSQL_USER=appuser
MYSQL_PASSWORD=your_password
MYSQL_ROOT_PASSWORD=your_root_password
```

Use your own credentials. Do not commit this file to Git.

### Start the application

From the project root, run:

```bash
docker compose up -d
```

Check the running containers:

```bash
docker compose ps
```

View application logs:

```bash
docker compose logs
```

Stop the application:

```bash
docker compose down
```

The named MySQL volume preserves database data when containers are stopped and recreated. Avoid using `docker compose down -v` unless you intentionally want to delete the persistent database volume.

## Kubernetes Deployment

Kubernetes is used as the primary orchestration platform, running locally through Minikube.

The Kubernetes manifests define:

- MySQL Deployment, Service and PersistentVolumeClaim.
- Coupon Service Deployment and ClusterIP Service.
- Product Service Deployment and ClusterIP Service.
- ConfigMaps for database configuration and initialisation.
- A Secret for database credentials.

### Start Minikube

```bash
minikube start
```

### Load the application images

The application images are loaded into Minikube's Docker environment:

```bash
minikube image load couponservice:v1
minikube image load productservice:v1
```

### Apply the Kubernetes manifests

Apply the database resources first:

```bash
kubectl apply -f kubernetes/mysql-secret.yaml
kubectl apply -f kubernetes/mysql-config.yaml
kubectl apply -f kubernetes/mysql-init.yaml
kubectl apply -f kubernetes/mysql.yaml
```

Then deploy the microservices:

```bash
kubectl apply -f kubernetes/couponservice.yaml
kubectl apply -f kubernetes/productservice.yaml
```

### Verify the deployment

Check the pods and services:

```bash
kubectl get pods
kubectl get services
```

Check persistent volume claims:

```bash
kubectl get pvc
```

### Access the services locally

Use port forwarding to access the Kubernetes services:

```bash
kubectl port-forward service/productservice 9092:9090
```

In a separate terminal:

```bash
kubectl port-forward service/couponservice 9093:9091
```

The services can then be accessed locally on ports 9092 and 9093 respectively.

## API Endpoints

### Product Service

Base path: `/productapi/products`

| Method | Endpoint | Description |
|---|---|---|
| GET | `/productapi/products` | Retrieve products |
| POST | `/productapi/products` | Create a product |

### Coupon Service

Base path: `/couponapi`

| Method | Endpoint | Description |
|---|---|---|
| GET | `/couponapi/coupons` | Retrieve coupons |
| GET | `/couponapi/coupons/{code}` | Retrieve a coupon by code |
| POST | `/couponapi/coupons` | Create a coupon |

## Persistence and Configuration

MySQL runs separately from the application containers and uses persistent storage.

The Kubernetes deployment uses a PersistentVolumeClaim for MySQL data, ensuring that database contents are not tied to the lifetime of an application pod.

Database credentials are provided through environment variables in Docker Compose and a Kubernetes Secret in the Kubernetes deployment. Configuration is kept outside the application images.

## Experiments and Evaluation

The project investigates four main areas:

1. **Repeatability** – Recreating the application from deployment definitions and verifying that services and persistent data remain available.
2. **Scalability** – Comparing application performance with different replica configurations under a controlled workload.
3. **Failure and Recovery** – Terminating an application pod during requests and observing Kubernetes recovery behaviour.
4. **Safe Change** – Deploying application updates, observing rollout behaviour and testing recovery from a flawed update.

Experimental results, measurements and supporting evidence are documented separately as part of the CA2 submission.

## AI Declaration

This README file was created with the assistance of AI.