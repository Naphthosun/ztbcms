main:
	echo "Hello ZTBCMS"

# 由 ThinkPHP 路由脚本处理带点号的多级控制器路径
serve:
	@echo "🚀 点击访问 ==> http://localhost:8081/"
	@echo ''
	@php -S 127.0.0.1:8081 -t ./tp6/public/ ./tp6/public/router.php

# 清除安装目录
clean-install:
	-@rm -rf tp6/app/install
	@echo '清除安装目录完毕!'

# runtime 还存放本地文件、会话和任务锁，只清理生成的 PHP 文件和缓存。
clean:
	@if [ -d tp6/runtime ]; then \
		find tp6/runtime \
			-type d \( -name storage -o -name session -o -name log \) -prune -o \
			-type f ! -name .gitignore \
			\( -name '*.php' -o -path '*/cache/*' -o -path '*/temp/*' -o -path '*/schema/*' \) \
			-exec rm -f {} +; \
	fi
	@echo "缓存清理完毕!"

.PHONY: main serve clean-install clean
