FROM odoo:16.0

USER root


COPY ./requirements.txt /etc/odoo/requirements.txt


RUN pip3 install -r /etc/odoo/requirements.txt

USER odoo
