# similar to $(shell pwd)
WORKDIR := $(CURDIR)
# := (static dosent update)
#  = (not static updates at each use of the variable)
ALL_VOLUMES = $(shell docker volume ls -q)

ALL_IMAGES = $(shell docker images -q)



build = cd $(WORKDIR)/srcs && docker compose up --build -d --wait

volumes = docker volume rm $(ALL_VOLUMES)

compose_down = cd $(WORKDIR)/srcs && docker compose down

remove_images = cd $(WORKDIR)/srcs && docker rmi --force $(ALL_IMAGES)

#***deletes networks and cache, and images that aren't launched***
prune = cd $(WORKDIR)/srcs && docker system prune -f --all --volumes

logs = cd $(WORKDIR)/srcs && docker compose logs

system_df = cd $(WORKDIR)/srcs && docker system df

images = cd $(WORKDIR)/srcs && docker images

container_ls = cd $(WORKDIR)/srcs && docker container ls

network_ls = cd $(WORKDIR)/srcs && docker network ls

network_inspect = cd $(WORKDIR)/srcs && docker network inspect inception

restarting = cd $(WORKDIR)/srcs && docker compose restart

volume_mp = cd $(WORKDIR)/srcs && docker volume inspect -f '"Mountpoint": "{{ .Mountpoint }}"' $(ALL_VOLUMES)

db_tables = cd $(WORKDIR) && docker exec -it mariadb sh -lc "mariadb -u root -p"$$(cat secrets/db_root_password.txt)" -e 'SHOW DATABASES; USE smagassa_db; SHOW TABLES; SELECT * FROM wp_users\G;'"

all: 
	@$(build)

volume:
	@cd $(WORKDIR)/srcs && $(volumes)

down:
	@$(compose_down) 

clean: down
	@$(remove_images)

fclean: clean
	@$(prune) && $(volumes)

restart:
	@$(restarting)

log: 
	@$(logs)

system:
	@$(system_df)

image:
	@$(images)

container:
	@$(container_ls)

network:
	@$(network_ls)

inspect:
	@$(network_inspect)

mountpoint:
	@$(volume_mp)

database:
	@$(db_tables)

cmd:
	@echo "commands available: volume, down, clean, fclean, restart, log, system, image, container, network, inspect, mountpoint, database, and re"


re: clean all

.PHONY: all volume down clean fclean restart log system image container network inspect mountpoint database re