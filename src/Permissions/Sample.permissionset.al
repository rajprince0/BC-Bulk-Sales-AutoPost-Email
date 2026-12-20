permissionset 60908 "BCR SAE 60908"
{
    Assignable = true;
    Permissions = codeunit "BCR Batch Email Counter" = X,
                  codeunit "BCR Sales Batch Post Mgt." = X,
                  codeunit "BCR Sales-Post Email" = X,
                  report "BCR Batch Post Sales Orders" = X;
}
