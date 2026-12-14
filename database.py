"""Shared MySQL connection settings for the command-line programs."""

import os
from getpass import getpass

import mysql.connector


def get_connection():
    password = os.environ.get("MYSQL_PASSWORD")
    if password is None:
        password = getpass("MySQL password: ")

    return mysql.connector.connect(
        host=os.environ.get("MYSQL_HOST", "localhost"),
        user=os.environ.get("MYSQL_USER", "root"),
        password=password,
        database=os.environ.get("MYSQL_DATABASE", "group_project"),
    )
