package SWF3_StructureNamespaces {

    // ------------------------------------------------------------------
    // Shared data types. The public import re-exports ScalarValues,
    // so any package that imports DataTypes::* also gets String and Integer.
    // ------------------------------------------------------------------
    package DataTypes {
        public import ScalarValues::*;

        enum def LogLevel {
            enum debug;
            enum info;
            enum warning;
            enum error;
        }
    }

    // ------------------------------------------------------------------
    // Reusable infrastructure components
    // ------------------------------------------------------------------
    package Infrastructure {
        private import DataTypes::*;

        abstract part def Database {
            attribute connectionLimit : Integer;
        }

        // A short name in angle brackets and a quoted name with spaces
        part def <PG> 'PostgreSQL Database' specializes Database {
            attribute :>> connectionLimit default 100;
        }

        // An alias gives an existing element a second name.
        alias Postgres for 'PostgreSQL Database';

        part def MessageQueue {
            attribute maxMessages : Integer default 10000;
        }

        part def Logger {
            attribute level : LogLevel default LogLevel::info;
        }
    }

    // ------------------------------------------------------------------
    // The application, which uses the infrastructure
    // ------------------------------------------------------------------
    package Application {
        private import DataTypes::*;
        private import Infrastructure::*;

        part def Worker;

        part def OrderService {
            // A constant value that never changes during the life of a service
            constant attribute serviceId : String;

            // Composite parts: the service owns them
            part workers : Worker [2..8];
            part logger : Logger [1];

            // Referential parts: the service uses them but does not own them
            ref part database : Database [1];
            ref part queue : MessageQueue [0..1];
        }

        part def ShopBackend {
            part mainDb : Postgres;
            part events : MessageQueue;

            part orders : OrderService {
                constant attribute :>> serviceId = "orders-v1";
                ref part :>> database = mainDb;
                ref part :>> queue = events;
            }
        }
    }
}
