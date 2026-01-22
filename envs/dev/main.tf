module "vpc" {
    source = "../../modules/vpc"

    vpc_name             = "${var.environment}-vpc"
    cidr_block           = var.vpc_cidr_block
    public_subnet_cidrs  = var.public_subnet_cidrs
    private_subnet_cidrs = var.private_subnet_cidrs
    availability_zones   = var.availability_zones
    environment          = var.environment
}

module "security" {
    source = "../../modules/security"

    vpc_id = module.vpc.vpc_id
    app_port = var.app_port
    db_port = var.db_port
    allowed_ssh_cidr = var.allowed_ssh_cidr
}

module "bastion" {
    source = "../../modules/bastion"

    environment = var.environment
    ami_id = var.ami_id
    public_key = var.public_key
    subnet_id = module.vpc.public_subnet_ids[0]
    security_group_id = module.security.bastion_sg_id
}

module "s3" {
    source = "../../modules/s3"

    bucket_name = "${var.environment}-bucket"

    tags = {
        Environment = var.environment
    }
}

module "rds" {
    source = "../../modules/rds"

    subnet_ids = module.vpc.private_subnet_ids
    security_group_id = module.security.rds_sg_id

    db_identifier = "${var.environment}-db"
    engine = var.db_engine
    engine_version = var.engine_version

    db_name        = "${var.environment}_db"
    db_username    = "${var.environment}_admin"
    instance_class = var.instance_class
    allocated_storage = 20
    backup_retention_period = var.backup_retention_period

    multi_az = false
    tags = {
        Environment = var.environment
    }
}

module "iam" {
    source = "../../modules/iam"

    role_name = "${var.environment}-ec2-role"
    s3_bucket_arn = module.s3.bucket_arn
    secret_arn = module.rds.secret_arn
}

module "ec2" {
    source = "../../modules/ec2"

    ami_id = var.ami_id
    instance_type = var.instance_type
    instance_count = var.instance_count
    subnet_ids = module.vpc.private_subnet_ids
    security_group_id = module.security.ec2_sg_id
    iam_instance_profile = module.iam.ec2_instance_profile_name
    key_name = module.bastion.key_pair_name
    user_data = base64encode(file("${path.module}/user_data_ubuntu.sh"))
}

module "alb" {
    source = "../../modules/alb"

    environment = var.environment
    vpc_id = module.vpc.vpc_id
    public_subnet_ids = module.vpc.public_subnet_ids
    alb_security_group_id = module.security.alb_sg_id
    app_port = var.app_port
    instance_ids = module.ec2.instance_ids
}
