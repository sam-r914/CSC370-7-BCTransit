# **BC Transit Accessibility - CSC 370**  

## **Project Description**  
This project intends to address the lack of easy-to-access information on the accessibility of BCTransit bus stops. Currently, in order to find out whether or not a specific bus stop is wheelchair accessible, you need to phone the BCTransit office. The idea behind this project is to make that information, as well as other bus stop features, easily accessible online.

## **Prerequisites**  
-   **Docker**  
    Windows download: https://docs.docker.com/desktop/setup/install/windows-install/  
    Linux download: https://docs.docker.com/desktop/setup/install/linux/  
    Mac download: https://docs.docker.com/desktop/setup/install/mac-install/  

## **Installation & Setup**  
1.  Ensure Docker Engine is running (Open Docker App)  
2.  Clone the repository  
    In terminal:  
    - `git clone https://github.com/sam-r914/CSC370-7-BCTransit.git`  
3.  Open terminal in project directory  
4.  To build the container run:  
    -  `docker compose up -d`   
5.  Database should now be deployed on your computer!  

## **Shut Down**  
*To shut down the container follow these steps:*  
1.  In terminal, press ctrl + C twice  
    -   This forces all containers and services to stop  
2.  In terminal, run:  
    -   `docker compose down -v`  
        -   This ensures all services are stopped and removed  
3.  Container has been successfully shut down  
**OR**  
1.  Open Docker  
2.  Navigate to container location  
3.  Manually stop container service  
## **Using the MySQL terminal client**
1. Start the docker container 
    - This will automatically create the bctransit database and populate tables

2. Run `docker exec -it csc370-7-bctransit-db-1 mysql -u root -p -D bctransit`
    - The root password can be found in docker-compose.yml

Now you can interact with the database! On container startup, the bus_stop, bus_route, and route_stops tables are populated with actual BCTransit data. We also load some placeholder rows into the tf_accessibility and ratings tables as a proof of concept of what they would like like.

### **Using the Database Roles**
The database has 3 roles, viewer, privileged, and admin. Admin has all the same privileges as the root user and is intended for use by application admin/managers. Viewer can only view most tables in database, excepting the privileged user tables and are only able to see the user_id in the user tables as well as a few other insert/update on ratings related tables. Privileged has more privileges than viewers, mainly so that they are able to update proposed changes and related actions, this restricts them from having full access to the database for security reasons. For current purposes this information is displayed here, once/if implementation of a UI comes into play, this information will no longer be readily available.

1. For 'viewer' role, run from the terminal: `docker exec -it csc370-7-bctransit-db-1 mysql -u bct_viewer -pViewerPass123! -D bctransit`

2. For 'privileged' role, run from the terminal: `docker exec -it csc370-7-bctransit-db-1 mysql -u bct_priv -pPrivPass123! -D bctransit`

3. For 'admin' role, run from the terminal: `docker exec -it csc370-7-bctransit-db-1 mysql -u bct_admin -pAdminPass123! -D bctransit`

## **Running SQL Scripts**  
- To output all values within bus_routes, bus_stop and route_stops run:  `docker compose exec data_export sh /export_tables.sh`  

- To output specific details regarding bus stops run:  `docker compose exec data_export sh /export_tables.sh bus_stop`  

- To output details of all wheelchair accessible bus stops run:  `docker compose exec data_export sh /export_tables.sh wheelchair`  

- To output accessibility along a specific route run:  `docker compose exec data_export sh /export_tables.sh bus_stop [route_id]`  
    - To obtain route id's, look at export file for routes.  