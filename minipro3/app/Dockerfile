# 베이스 이미지 : CentOS Stream 9
FROM quay.io/centos/centos:9

# 웹 서버(httpd) 설치. 설치 후 캐시를 지워 이미지 크기를 줄인다.
RUN yum -q -y install httpd && yum clean all

# html 파일만 웹 폴더로 복사한다.
# COPY . 을 쓰면 buildspec.yml까지 웹에 공개된다.
COPY *.html /var/www/html/

# 컨테이너가 사용하는 포트
EXPOSE 80

# 컨테이너가 시작될 때 웹 서버를 실행한다.
# FOREGROUND로 실행해야 컨테이너가 바로 종료되지 않는다.
CMD ["/usr/sbin/httpd", "-D", "FOREGROUND"]
