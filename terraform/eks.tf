module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "19.15.1"

  cluster_name = var.cluster_name
  cluster_endpoint_public_access = true

  enable_irsa = true   # === OIDC ENABLED ===

  cluster_addons = {
    coredns    = { most_recent = true }
    kube-proxy = { most_recent = true }
    vpc-cni    = { most_recent = true }
  }

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  eks_managed_node_groups = {
    panda = {
      min_size     = 2
      max_size     = 4
      desired_size = 2

      instance_types = ["t3.small"]
      capacity_type  = "SPOT"

      iam_role_additional_policies = {
        AmazonEBSCSIDriverPolicy = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
        ALBIngress              = "arn:aws:iam::aws:policy/AWSLoadBalancerControllerIAMPolicy"
        AutoScaling             = "arn:aws:iam::aws:policy/AutoScalingFullAccess"
      }

      labels = {
        lifecycle = "ec2-autoscaler"
      }
    }
  }

  tags = {
    Project = "ingress-demo"
  }
}