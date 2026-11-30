Mini Project 2 asks you to build a complete, tested and documented dbt pipeline from raw source tables to business-ready marts. It is a standalone exercise in dbt and ELT skills, worth 15% of your final grade, and it uses a different [dataset](https://northeastern.instructure.com/courses/257979/files/43409772?wrap=1)[Download dataset](https://northeastern.instructure.com/courses/257979/files/43409772/download?download_frd=1) than both your Final Project and Mini Project 1 so that each assessment tests the skill on its own.

You will be provided with a dataset of three to five source tables and a short business context. Build a layered dbt project that transforms the raw data into tested, documented marts. Select each heading below to review the requirements for each deliverable. 

-----

dbt project

- Build a three-layer dbt project with staging, intermediate and marts models plus a snapshot.
  - **Staging:** one model per source table, cleaning, renaming and type-casting, referencing raw tables with the source function.
  - **Intermediate:** at least one model that joins or reshapes staging data, referencing upstream models with the ref function only.
  - **Marts:** at least one fact model and one dimension model, materialized as tables, built entirely through ref.
  - **Snapshot:** at least one slowly changing dimension Type 2 snapshot using the check or timestamp strategy.
  - **Runs clean:** dbt run and dbt test both complete without errors, with no hardcoded table names anywhere. Submit screenshots of both.

-----

Dbt test with annotation

Write at least five tests across your models, covering the full variety: unique, not_null, accepted_values, relationships and one custom SQL test that validates a real business rule.

Annotate each test to explain why it matters for this specific dataset and what would break downstream if it failed. The annotations carry most of this deliverable’s weight: listing tests is mechanical, but explaining the consequence of a failure is where understanding is assessed.

----

screencast

tour the project structure, open one or two key models, trace the lineage in the DAG from source to mart, show dbt run and dbt test succeeding and explain your snapshot strategy.