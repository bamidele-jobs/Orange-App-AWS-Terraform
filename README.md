# Orange-App-AWS-Terraform
Building a scalable AWS application environment using Infrastructure as Code
    
**Project Overview**: This project documents my hands-on experience provisioning an AWS application environment using Terraform. Before this project, I had already built an AWS three-tier architecture manually using the AWS Management Console. Although that experience helped me understand how different AWS services work together, I wanted to take things further. Rather than relying on manual configuration, I wanted to define the infrastructure in code, organise it into separate configuration files and use Terraform to manage the dependencies between AWS resources.

This repository demonstrates my practical experience with Orange App Infrastructure with Terraform
The current Terraform configuration focuses on the public and private application infrastructure. A private database tier is planned as a future extension.

**Project Objectives**

1. Recreate my AWS application infrastructure using Terraform instead of manually configuring resources.
2. Deploy infrastructure across two AWS Availability Zones.
3. Separate public-facing resources from private application servers.
4. Configure secure communication between infrastructure components.
5. Introduce load balancing to distribute incoming HTTP traffic.
6. Use an Auto Scaling Group to manage application EC2 instances.
7. Configure automatic scaling based on CPU utilisation.
8. Automate Apache installation using a Bash bootstrap script and EC2 User Data.
9. Improve my understanding of Terraform dependencies, variables, resource references and state management.
10. Document the project professionally as part of my DevOps engineering portfolio.

**Architecture Diagram**

The diagram represents the intended network and application traffic paths. 
How the Architecture Works
When a user accesses the Orange App, the request reaches the internet-facing Application Load Balancer. The ALB listens for HTTP requests on port 80 and forwards them to the orange-tg Target Group. The Target Group is associated with an Auto Scaling Group responsible for managing EC2 application instances in two private subnets. A NAT Gateway provides outbound internet connectivity for private instances, allowing them to download packages without requiring public IP addresses. Administrative SSH access is provided through a Bastion Host in the public subnet for troubleshooting my Orange App Server. Security Groups control which components are permitted to communicate.
![Architecture Diagram](images/Architecture.png)

**Networking Infrastructure**

**Orange App VPC**
The foundation of the project is a custom VPC. The VPC provides the network environment for the application infrastructure.
DNS support and DNS hostnames are enabled to support communication between AWS resources.
The infrastructure is deployed in the AWS London Region:
Region: eu-west-2
Availability Zones: eu-west-2a and eu-west-2b
VPC: Orange-App-VPC
VPC CIDR: 10.0.0.0/16

![VPC Configuration](images/VPC.png)

**The Subnets**
I created four subnets across two Availability Zones.
Subnet	CIDR Block	Availability Zone	Purpose
Public Subnet 2a	10.0.1.0/24	eu-west-2a	Public infrastructure
Public Subnet 2b	10.0.2.0/24	eu-west-2b	ALB availability
Private Subnet 2a	10.0.3.0/24	eu-west-2a	Application EC2 instances
Private Subnet 2b	10.0.4.0/24	eu-west-2b	Application EC2 instances
The public subnets have routing through an Internet Gateway while the private subnets use a NAT Gateway for outbound internet access.

![Subnets](images/subnets.png)

**Internet Gateway**
The Internet Gateway provides an internet routing path for resources in public subnets. The public route table contains a Public Route Table that is associated with both public subnets.

![Internet Gateway](images/IGW.png)

**NAT Gateway**
The NAT Gateway is provisioned in Public Subnet 2a and associated with an Elastic IP, this enables private application instances to initiate outbound internet connections.
The private route table contains:
![NAT Gateway](<images/NAT GW.png>)

A private subnet is not defined simply by whether an instance has a public IP address.  Route tables, gateway configuration and security rules all contribute to how network traffic flows.
Both private subnets use one NAT Gateway. This is sufficient for my learning environment but introduces a dependency on one Availability Zone for outbound connectivity. This was due to financial implication of NAT Gateway.

**Security Group Configuration**
I created three Security Groups:
- Orange-BastionHost-SG	for administrative access	through SSH from my public IP
- Orange-App-ALB-SG	for internet entry point	through HTTP to Orange App, this mean that the application Security Group uses another Security Group as the source for incoming HTTP traffic.
- Orange-App-SG	for Private application servers	HTTP 80 from ALB SG and SSH from Bastion SG

![Security Groups](<images/security grp.png>)

This approach is more controlled than allowing inbound HTTP traffic from every public IP address. The dedicated application Security Group also permits SSH access from the Bastion Host Security Group.

**Bastion Host**
I provisioned a Bastion Host Server using Terraform. It is deployed in subnet 2a, its main purpose is to provide a controlled administrative entry point for accessing my Orange app servers in private subnets. The Bastion Host allows SSH access to be restricted to a known public IP address, while private application instances accept SSH traffic from the Bastion Security Group.

![Bastion Host Security Groups](<images/Bastion SG.png>)

What I learned with this approach is simple,  administrative access and application access serve different purposes and should be controlled separately. A future improvement would be to explore AWS Systems Manager Session Manager to reduce reliance on public SSH access.

**Application Load Balancer**
I created an internet-facing Application Load Balancer named "orange-app-alb". Instead of exposing individual application servers directly, the ALB provides a central entry point and it is deployed across the two public subnets. It uses the Orange-App-ALB-SG Security Group. The ALB listener forwards HTTP requests to the Target Group. It can distribute requests across healthy application instances and stop routing traffic to targets that fail health checks.

![Target Group Configuration](<images/Target group.png>)

**EC2 Auto Scaling**
The application servers are managed by an Auto Scaling Group named "Orange-App-ASG". The ASG is configured to launch application instances in both private subnets. It also uses ELB health checks with a 300-second grace period.

![Auto Scaling Group](images/ASG.png)

I also configured an Auto Scaling policy targeting 60% average CPU utilisation. The policy allows AWS Auto Scaling to adjust capacity in response to CPU utilisation, within the configured ASG limits.

![Auto Scaling CPU Configuration](<images/AS CPU.png>)

I also configured an instance-refresh strategy.
instance_refresh {
  strategy = "Rolling"

  preferences {
    min_healthy_percentage = 50
    instance_warmup        = 180
  }
}

This provides a mechanism for gradually replacing instances when supported ASG configuration changes trigger a refresh.

I now understand that An Auto Scaling Group manages desired instance capacity, while scaling policies define when AWS should adjust that capacity.

**EC2 Launch Template** 
The application Launch Template is defined in application.tf

![Launch Template](<images/LT.png>)

Apache Bootstrap Script
I created a Bash script which is responsible for:
1. Updating the operating system packages.
2. Installing Apache HTTP Server.
3. Starting Apache.
4. Enabling Apache to start automatically.
5. Creating the Orange App HTML webpage.

![User Data Bootstrap](<images/Bootstrap.png>)

Integrating the Script with Terraform
The Launch Template can execute the script using EC2 User Data.
user_data = base64encode(
  file("${path.module}/bootstrap.sh")
)

Terraform reads the file and Base64-encodes it for the EC2 Launch Template.This is when a new EC2 instance launches, cloud-init can execute the script automatically. Manually configuring Apache on every new EC2 instance would make instance replacement more difficult, so automated bootstrapping allows newly launched instances to receive a consistent initial application configuration.

🧩 7. Terraform Project Structure
I organised the Terraform configuration into separate files to make the infrastructure easier to understand and maintain.
orange-app-terraform/
│
├── alb.tf
├── application.tf
├── autoscaling.tf
├── bastion.tf
├── bootstrap.sh
├── instances.tf
├── networking.tf
├── outputs.tf
├── providers.tf
├── security-groups.tf
├── variables.tf
│
├── terraform.tfvars.example
├── .gitignore
├── README.md
│
└── images/
    └── orange-app-architecture.png

Although the infrastructure is divided into different files, Terraform treats all .tf files in the same directory as one root module.
providers.tf: AWS provider configuration
variables.tf: Reusable Terraform input variables
networking.tf: VPC routing, Internet Gateway, NAT Gateway and route tables
security-groups.tf:	Network access controls
bastion.tf:	Bastion Host EC2 instance
alb.tf:	Application Load Balancer, Target Group and listener
application.tf:	AMI lookup and application Launch Template
autoscaling.tf:	Auto Scaling Group and CPU scaling policy
instances.tf:	Additional standalone EC2 resource in the current configuration
bootstrap.sh:	Apache installation and application setup
outputs.tf:	Infrastructure outputs

**Challenges and Lessons Learned In This Project**
This project wasn't just about writing Terraform configuration files. I encountered several problems that helped me understand how Terraform works.

**Challenge 1** — Duplicate Variable Declaration
I initially declared the same Terraform variable in more than one file.
Terraform returned a duplicate variable declaration error. I learned that Terraform loads all .tf files within the same module together. A variable can only be declared once within that module. I learned to keep shared input variables organised in variables.tf.

**Challenge 2** — Undeclared Resource References
I encountered errors when Terraform couldn't locate referenced Security Groups and route-table associations. This taught me that Terraform resource addresses must match the declared resource type and label, this helps me to be more careful with my naming conventions.

**Challenge 3** — Understanding Network Dependencies
The NAT Gateway depends on public networking, and the application instances depend on the private subnet configuration.

**Challenge 4** — Automating Application Configuration
Manually installing Apache on individual EC2 instances is not ideal when instances are managed by an Auto Scaling Group. This is the reason why I created a Bash bootstrap script and worked on integrating it into the Launch Template using Base64-encoded User Data. This introduced me to repeatable instance configuration.

**Key Skills Demonstrated**
Through this project, I've gained practical experience in:
**Infrastructure as Code**: Writing and organising Terraform configurations, understanding dependencies, reviewing execution plans and managing infrastructure changes.
**AWS Networking**: Designing VPCs, subnets, gateways, route tables and network communication paths.
**Cloud Security**: Configuring Security Groups, controlling SSH access and separating public infrastructure from private application resources.
**Compute and Scaling**: Using EC2 Launch Templates, Auto Scaling Groups, target groups and scaling policies.
**Linux and Automation**: Working with Amazon Linux, Apache HTTP Server, Bash scripts and EC2 User Data.
**Troubleshooting**: Investigating Terraform configuration errors, resource-reference issues, network dependencies and application bootstrapping problems.

**Future Improvements**: This project is part of my ongoing DevOps learning journey.

*Complete the Database Tier which I have not really worked on in this project. I will Introduce Amazon RDS MySQL in private database subnets and connect it to an application backend.
Improve Application Deployment
*Complete and verify User Data integration, then explore versioned application artifacts stored in Amazon S3.
*Introduce CI/CD
*Use GitHub Actions or Jenkins to automate Terraform formatting, validation and deployment workflows


Thank you for taking your time to look into this project.
