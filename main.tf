data "aws_vpc" "my_vpc" {
  default = true
}

data "aws_subnets" "subnet" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.my_vpc.id]
  }
}

resource "aws_iam_role" "cluster_role" {
  name = "eks_cluster_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "eks.amazonaws.com"
      }
    }]
  })
}

resource "aws_eks_cluster" "eks_cluster" {
  name     = "my-clu"
  role_arn = aws_iam_role.cluster_role.arn
  version  = "1.29"

  vpc_config {
    subnet_ids = data.aws_subnets.subnet.ids
  }

  depends_on = [
    aws_iam_role_policy_attachment.cluster_policy_attach
  ]
}

resource "aws_eks_node_group" "worker_node_grpup" {
  cluster_name    = aws_eks_cluster.eks_cluster.name
  node_group_name = "node01"
  node_role_arn   = aws_iam_role.worker_node_role.arn
  subnet_ids      = data.aws_subnets.subnet.ids

  instance_types = ["c7i.large"]

  scaling_config {
    desired_size = 2
    max_size     = 2
    min_size     = 2
  }
}
