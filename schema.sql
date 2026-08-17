--
-- PostgreSQL database dump
--

\restrict CopTvX1yrwkQwZb8yF0qt1oArwvVLG1Sw5DDc3PmJ9pMgPdQyW1rIorfenaEAKt

-- Dumped from database version 18.4
-- Dumped by pg_dump version 18.4

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: olist_products_dataset; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.olist_products_dataset (
    product_id text NOT NULL,
    product_category_name text,
    product_name_lenght integer,
    product_description_lenght integer,
    product_photos_qty integer,
    product_weight_g integer,
    product_length_cm integer,
    product_height_cm integer,
    product_width_cm integer
);


ALTER TABLE public.olist_products_dataset OWNER TO postgres;

--
-- Name: product_category_name_translation; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_category_name_translation (
    product_category_name text CONSTRAINT product_category_name_translatio_product_category_name_not_null NOT NULL,
    product_category_name_english text
);


ALTER TABLE public.product_category_name_translation OWNER TO postgres;

--
-- Name: bi_dim_product; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.bi_dim_product AS
 SELECT p.product_id,
    COALESCE(t.product_category_name_english, p.product_category_name) AS category,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm,
    ((p.product_length_cm * p.product_height_cm) * p.product_width_cm) AS volume_cm3
   FROM (public.olist_products_dataset p
     LEFT JOIN public.product_category_name_translation t ON ((t.product_category_name = p.product_category_name)));


ALTER VIEW public.bi_dim_product OWNER TO postgres;

--
-- Name: olist_customers_dataset; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.olist_customers_dataset (
    customer_id text NOT NULL,
    customer_unique_id text,
    customer_zip_code_prefix text,
    customer_city text,
    customer_state text
);


ALTER TABLE public.olist_customers_dataset OWNER TO postgres;

--
-- Name: olist_orders_dataset; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.olist_orders_dataset (
    order_id text NOT NULL,
    customer_id text,
    order_status text,
    order_purchase_timestamp timestamp without time zone,
    order_approved_at timestamp without time zone,
    order_delivered_carrier_date timestamp without time zone,
    order_delivered_customer_date timestamp without time zone,
    order_estimated_delivery_date timestamp without time zone
);


ALTER TABLE public.olist_orders_dataset OWNER TO postgres;

--
-- Name: bi_fact_order; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.bi_fact_order AS
 SELECT o.order_id,
    o.customer_id,
    o.order_status,
    (o.order_purchase_timestamp)::date AS purchase_date,
    (date_trunc('month'::text, o.order_purchase_timestamp))::date AS purchase_month,
    (o.order_delivered_customer_date)::date AS delivered_date,
    (o.order_estimated_delivery_date)::date AS estimated_date,
        CASE
            WHEN ((o.order_status = 'delivered'::text) AND (o.order_delivered_customer_date IS NOT NULL)) THEN ((o.order_delivered_customer_date)::date - (o.order_purchase_timestamp)::date)
            ELSE NULL::integer
        END AS delivery_days,
        CASE
            WHEN ((o.order_status = 'delivered'::text) AND (o.order_delivered_customer_date IS NOT NULL) AND (o.order_estimated_delivery_date IS NOT NULL) AND ((o.order_delivered_customer_date)::date > (o.order_estimated_delivery_date)::date)) THEN 1
            ELSE 0
        END AS is_late,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state
   FROM (public.olist_orders_dataset o
     JOIN public.olist_customers_dataset c ON ((c.customer_id = o.customer_id)));


ALTER VIEW public.bi_fact_order OWNER TO postgres;

--
-- Name: olist_order_reviews_dataset; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.olist_order_reviews_dataset (
    review_id text,
    order_id text,
    review_score integer,
    review_comment_title text,
    review_comment_message text,
    review_creation_date timestamp without time zone,
    review_answer_timestamp timestamp without time zone
);


ALTER TABLE public.olist_order_reviews_dataset OWNER TO postgres;

--
-- Name: bi_fact_review_latest; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.bi_fact_review_latest AS
 SELECT DISTINCT ON (order_id) order_id,
    review_score,
    review_creation_date,
    review_answer_timestamp
   FROM public.olist_order_reviews_dataset r
  ORDER BY order_id, review_creation_date DESC NULLS LAST;


ALTER VIEW public.bi_fact_review_latest OWNER TO postgres;

--
-- Name: olist_order_items_dataset; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.olist_order_items_dataset (
    order_id text,
    order_item_id integer,
    product_id text,
    seller_id text,
    shipping_limit_date timestamp without time zone,
    price numeric,
    freight_value numeric
);


ALTER TABLE public.olist_order_items_dataset OWNER TO postgres;

--
-- Name: olist_order_payments_dataset; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.olist_order_payments_dataset (
    order_id text,
    payment_sequential integer,
    payment_type text,
    payment_installments integer,
    payment_value numeric
);


ALTER TABLE public.olist_order_payments_dataset OWNER TO postgres;

--
-- Name: olist_sellers_dataset; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.olist_sellers_dataset (
    seller_id text NOT NULL,
    seller_zip_code_prefix text,
    seller_city text,
    seller_state text
);


ALTER TABLE public.olist_sellers_dataset OWNER TO postgres;

--
-- Name: bi_fact_sales; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.bi_fact_sales AS
 SELECT oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    (oi.shipping_limit_date)::date AS shipping_limit_date,
    oi.price,
    oi.freight_value,
    fo.customer_id,
    fo.customer_unique_id,
    fo.order_status,
    fo.purchase_date,
    fo.purchase_month,
    fo.delivered_date,
    fo.estimated_date,
    fo.delivery_days,
    fo.is_late,
    fo.customer_city,
    fo.customer_state,
    dp.category,
    r.review_score,
    p.payment_type,
    p.payment_installments,
    p.payment_value,
    s.seller_city,
    s.seller_state
   FROM (((((public.olist_order_items_dataset oi
     JOIN public.bi_fact_order fo ON ((fo.order_id = oi.order_id)))
     LEFT JOIN public.bi_dim_product dp ON ((dp.product_id = oi.product_id)))
     LEFT JOIN public.bi_fact_review_latest r ON ((r.order_id = oi.order_id)))
     LEFT JOIN public.olist_order_payments_dataset p ON ((p.order_id = oi.order_id)))
     LEFT JOIN public.olist_sellers_dataset s ON ((s.seller_id = oi.seller_id)));


ALTER VIEW public.bi_fact_sales OWNER TO postgres;

--
-- Name: bi_payments_order; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.bi_payments_order AS
 SELECT order_id,
    sum(payment_value) AS order_payment_value,
    max(payment_installments) AS order_payment_installments,
    (array_agg(payment_type ORDER BY payment_value DESC NULLS LAST))[1] AS order_payment_type
   FROM public.olist_order_payments_dataset op
  GROUP BY order_id;


ALTER VIEW public.bi_payments_order OWNER TO postgres;

--
-- Name: olist_geolocation_dataset; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.olist_geolocation_dataset (
    geolocation_zip_code_prefix text,
    geolocation_lat numeric,
    geolocation_lng numeric,
    geolocation_city text,
    geolocation_state text
);


ALTER TABLE public.olist_geolocation_dataset OWNER TO postgres;

--
-- Name: olist_customers_dataset olist_customers_dataset_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.olist_customers_dataset
    ADD CONSTRAINT olist_customers_dataset_pkey PRIMARY KEY (customer_id);


--
-- Name: olist_orders_dataset olist_orders_dataset_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.olist_orders_dataset
    ADD CONSTRAINT olist_orders_dataset_pkey PRIMARY KEY (order_id);


--
-- Name: olist_products_dataset olist_products_dataset_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.olist_products_dataset
    ADD CONSTRAINT olist_products_dataset_pkey PRIMARY KEY (product_id);


--
-- Name: olist_sellers_dataset olist_sellers_dataset_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.olist_sellers_dataset
    ADD CONSTRAINT olist_sellers_dataset_pkey PRIMARY KEY (seller_id);


--
-- Name: product_category_name_translation product_category_name_translation_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_category_name_translation
    ADD CONSTRAINT product_category_name_translation_pkey PRIMARY KEY (product_category_name);


--
-- Name: ix_customers_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_customers_customer_id ON public.olist_customers_dataset USING btree (customer_id);


--
-- Name: ix_customers_state; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_customers_state ON public.olist_customers_dataset USING btree (customer_state);


--
-- Name: ix_items_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_items_order_id ON public.olist_order_items_dataset USING btree (order_id);


--
-- Name: ix_items_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_items_product_id ON public.olist_order_items_dataset USING btree (product_id);


--
-- Name: ix_items_seller_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_items_seller_id ON public.olist_order_items_dataset USING btree (seller_id);


--
-- Name: ix_orders_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_orders_customer_id ON public.olist_orders_dataset USING btree (customer_id);


--
-- Name: ix_orders_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_orders_order_id ON public.olist_orders_dataset USING btree (order_id);


--
-- Name: ix_orders_purchase_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_orders_purchase_date ON public.olist_orders_dataset USING btree (order_purchase_timestamp);


--
-- Name: ix_payments_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_payments_order_id ON public.olist_order_payments_dataset USING btree (order_id);


--
-- Name: ix_reviews_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_reviews_order_id ON public.olist_order_reviews_dataset USING btree (order_id);


--
-- Name: olist_order_items_dataset fk_items_orders; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.olist_order_items_dataset
    ADD CONSTRAINT fk_items_orders FOREIGN KEY (order_id) REFERENCES public.olist_orders_dataset(order_id);


--
-- Name: olist_order_items_dataset fk_items_products; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.olist_order_items_dataset
    ADD CONSTRAINT fk_items_products FOREIGN KEY (product_id) REFERENCES public.olist_products_dataset(product_id);


--
-- Name: olist_order_items_dataset fk_items_sellers; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.olist_order_items_dataset
    ADD CONSTRAINT fk_items_sellers FOREIGN KEY (seller_id) REFERENCES public.olist_sellers_dataset(seller_id);


--
-- Name: olist_orders_dataset fk_orders_customers; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.olist_orders_dataset
    ADD CONSTRAINT fk_orders_customers FOREIGN KEY (customer_id) REFERENCES public.olist_customers_dataset(customer_id);


--
-- Name: olist_order_payments_dataset fk_payments_orders; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.olist_order_payments_dataset
    ADD CONSTRAINT fk_payments_orders FOREIGN KEY (order_id) REFERENCES public.olist_orders_dataset(order_id);


--
-- Name: olist_order_reviews_dataset fk_reviews_orders; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.olist_order_reviews_dataset
    ADD CONSTRAINT fk_reviews_orders FOREIGN KEY (order_id) REFERENCES public.olist_orders_dataset(order_id);


--
-- PostgreSQL database dump complete
--

\unrestrict CopTvX1yrwkQwZb8yF0qt1oArwvVLG1Sw5DDc3PmJ9pMgPdQyW1rIorfenaEAKt

