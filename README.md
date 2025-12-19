# Garden Data ITA – Database Design Project

Academic project developed for a **Database Systems** course during a BSc in Computer Science.

The project consists of the design and implementation of a relational database supporting the *Grandi Giardini Italiani* network, a platform aimed at promoting and managing major Italian gardens, their events, services, and related content.

The database is designed to support multiple user perspectives and high-frequency operations through a structured conceptual, logical, and physical design process.

**Authors**
- Giovanni Orlandi  
- Francesco Mancuso  
- Luca Ballotti  

---

## Project Overview

The database supports three main user views:

- **Client**: end users purchasing tickets or itineraries, both registered and anonymous
- **Botanist**: experts responsible for writing articles and performing sustainability evaluations
- **Curator**: garden administrators managing parks, events, tickets, and associations

The system models complex real-world interactions such as ticketing, itineraries, garden management history, botanical evaluations, and editorial content.

---

## Design Process

The project follows a complete database design workflow:

1. **Requirements analysis** for each user view  
2. **Conceptual design** using separate E-R schemas (Client, Botanist, Curator)
3. **Integration** into a global E-R schema
4. **Logical design**, including:
   - redundancy analysis
   - hierarchy elimination
   - derived data evaluation
5. **Relational schema definition**
6. **Physical optimization** through indexes and access path analysis

Design decisions are driven by estimated data volumes and operation frequencies.

---

## Key Features

- Support for registered and anonymous clients
- Ticketing system with multiple tariff types (entrance, restaurant, hotel)
- Itinerary composition with discounts
- Garden management with historical tracking
- Botanical articles and research teams
- Sustainability evaluation modules and scoring
- Associations of curators with leader roles
- High-frequency operations optimized through indexing and redundancy

---

## Repository Structure

sql/
├── schema.sql # Relational schema, domains, constraints, triggers
├── inserts.sql # Data population scripts
├── queries.sql # Operational queries (Op.1 – Op.15)
└── indexes.sql # Indexes and physical optimization

docs/
└── report.pdf # Full project documentation


---

## Main Operations

The database supports a set of representative operations, including:

- Ticket and itinerary purchases
- Event and show organization
- Botanical article publication
- Sustainability evaluations
- Attendance analytics per garden and service
- Validation of ticket usage

Operations are designed and evaluated based on realistic access frequencies.

---

## Notes

This repository is intended as an **academic database design project**.  
It focuses on modeling accuracy, integrity constraints, and performance-aware design rather than application-level development.

All credentials and data are for demonstration purposes only.
