#!/bin/bash
# Register SuperNode certificates inside deployment

flwr supernode register ./keys/client_credentials_1.pub . local-deployment
flwr supernode register ./keys/client_credentials_2.pub . local-deployment