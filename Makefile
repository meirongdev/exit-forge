# exit-forge — 常用操作入口
#
# 约定：
#   - 真机部署默认只做 dry-run；真正下发需显式 CONFIRM=yes（见 AGENTS.md）
#   - 本地 harness / 监控目标可直接跑，不触碰真机
#
# 常用变量：
#   TAGS=gost          只跑某个 tag（gost / firewall / central）
#   LIMIT=sg1          限定主机
#   ANSIBLE_ARGS="-k"  透传额外参数（如密码登录 -k、-vvv）
#   NODE=gost-sg2      harness 里要 stop/start 的容器

SHELL       := /usr/bin/env bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help

ANSIBLE_DIR := ansible
TEST_DIR    := test
MONITOR_DIR := monitor

INVENTORY    := inventory/hosts.yml
PLAYBOOK     := site.yml
ANSIBLE_ARGS ?=
TAGS         ?=
LIMIT        ?=
NODE         ?= gost-sg2

TAG_ARG   := $(if $(TAGS),--tags $(TAGS),)
LIMIT_ARG := $(if $(LIMIT),--limit $(LIMIT),)
AP        := ansible-playbook $(PLAYBOOK) $(TAG_ARG) $(LIMIT_ARG) $(ANSIBLE_ARGS)
COMPOSE   := docker compose -f $(TEST_DIR)/docker-compose.yml

.PHONY: help hosts ping syntax check deploy deploy-gost deploy-firewall deploy-central \
        up down ps logs verify stop-node start-node \
        collect report lint clean

help: ## 显示所有可用目标
	@awk 'BEGIN {FS = ":.*##"; printf "\n用法:  make \033[36m<target>\033[0m [VAR=值]\n"} \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } \
		/^[a-zA-Z0-9_.-]+:.*?##/ { printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)
	@echo

##@ Ansible（真机；默认只读/演练）
hosts: ## 列出 inventory 主机（不执行）
	cd $(ANSIBLE_DIR) && ansible-playbook -i $(INVENTORY) $(PLAYBOOK) --list-hosts

ping: ## 连通性检查（ansible -m ping）
	cd $(ANSIBLE_DIR) && ansible all -i $(INVENTORY) -m ping $(ANSIBLE_ARGS)

syntax: ## playbook 语法检查（不执行）
	cd $(ANSIBLE_DIR) && ansible-playbook $(PLAYBOOK) --syntax-check

check: ## 演练模式 dry-run（--check --diff，不改动真机）
	cd $(ANSIBLE_DIR) && $(AP) --check --diff

deploy: ## 正式下发到真机（需 CONFIRM=yes；可配 TAGS/LIMIT）
ifneq ($(CONFIRM),yes)
	@echo "拒绝执行：这会改动真实出口节点/中央层。"
	@echo "先跑 'make check' 演练；确认后用 'make deploy CONFIRM=yes [TAGS=gost] [LIMIT=sg1]'"
	@exit 1
else
	cd $(ANSIBLE_DIR) && $(AP)
endif

deploy-gost: ## 只部署出口节点 gost（需 CONFIRM=yes）
	@$(MAKE) deploy TAGS=gost CONFIRM=$(CONFIRM)

deploy-firewall: ## 只配置防火墙限源（需 CONFIRM=yes）
	@$(MAKE) deploy TAGS=firewall CONFIRM=$(CONFIRM)

deploy-central: ## 只部署中央多池 easy_proxies（需 CONFIRM=yes）
	@$(MAKE) deploy TAGS=central CONFIRM=$(CONFIRM)

##@ 本地运行期 harness（docker compose，不碰真机）
up: ## 起本地 harness（4 gost + 4 池）
	$(COMPOSE) up -d

down: ## 停并清理本地 harness（含 volume）
	$(COMPOSE) down -v

ps: ## 查看 harness 容器状态
	$(COMPOSE) ps

logs: ## 跟随 harness 日志（Ctrl-C 退出）
	$(COMPOSE) logs -f --tail=100

verify: ## 跑 test/verify.sh 冒烟检查（需先 make up）
	cd $(TEST_DIR) && ./verify.sh

stop-node: ## 停掉一个节点做故障转移验证（NODE=gost-sg2）
	$(COMPOSE) stop $(NODE)

start-node: ## 恢复该节点（NODE=gost-sg2）
	$(COMPOSE) start $(NODE)

##@ 池侧被动观测
collect: ## 采一轮池状态（含出口 IP 探针）
	cd $(MONITOR_DIR) && PROBE_EGRESS=1 ./collect.sh

report: ## 汇总采集结果 / 告警要点
	cd $(MONITOR_DIR) && ./report.sh

##@ 质量与清理
lint: ## yamllint + ansible-lint + shellcheck（缺哪个跳哪个）
	@fail=0; \
	if command -v yamllint >/dev/null 2>&1; then \
		echo "== yamllint =="; yamllint $(ANSIBLE_DIR) $(TEST_DIR) || fail=1; \
	else echo "-- 跳过 yamllint（未安装）"; fi; \
	if command -v ansible-lint >/dev/null 2>&1; then \
		echo "== ansible-lint =="; (cd $(ANSIBLE_DIR) && ansible-lint) || fail=1; \
	else echo "-- 跳过 ansible-lint（未安装）"; fi; \
	if command -v shellcheck >/dev/null 2>&1; then \
		echo "== shellcheck =="; shellcheck $(MONITOR_DIR)/*.sh $(TEST_DIR)/*.sh || fail=1; \
	else echo "-- 跳过 shellcheck（未安装）"; fi; \
	echo "安装：brew install yamllint ansible-lint shellcheck"; \
	exit $$fail

clean: ## 删除本地瞬态产物（monitor/state、test/logs）
	@echo "将删除: $(MONITOR_DIR)/state $(TEST_DIR)/logs"
	rm -rf $(MONITOR_DIR)/state $(TEST_DIR)/logs
