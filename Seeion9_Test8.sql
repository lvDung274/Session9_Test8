DROP TABLE IF EXISTS Orders CASCADE;
DROP TABLE IF EXISTS Customers CASCADE;

CREATE TABLE Customers (
                           customer_id SERIAL PRIMARY KEY,
                           name VARCHAR(100),
                           total_spent NUMERIC(10,2) DEFAULT 0.00
);

CREATE TABLE Orders (
                        order_id SERIAL PRIMARY KEY,
                        customer_id INT,
                        total_amount NUMERIC(10,2),
                        CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

INSERT INTO Customers (customer_id, name, total_spent) VALUES
                                                           (1, 'Nguyen Van A', 0.00),
                                                           (2, 'Tran Thi B', 500.00);

CREATE OR REPLACE PROCEDURE add_order_and_update_customer(
    p_customer_id INT,
    p_amount NUMERIC
)
    LANGUAGE plpgsql
AS $$
DECLARE
    v_exists BOOLEAN;
BEGIN
    -- Kiểm tra xem khách hàng có tồn tại hay không
    SELECT EXISTS (
        SELECT 1
        FROM Customers
        WHERE customer_id = p_customer_id
    ) INTO v_exists;

    IF NOT v_exists THEN
        RAISE EXCEPTION 'Khách hàng với ID % không tồn tại', p_customer_id;
    END IF;

    -- Sử dụng khối BEGIN...EXCEPTION để bắt lỗi khi thực hiện thêm đơn hàng hoặc cập nhật
    BEGIN
        -- Thêm đơn hàng mới vào bảng Orders
        INSERT INTO Orders (customer_id, total_amount)
        VALUES (p_customer_id, p_amount);

        -- Cập nhật tổng tiền total_spent trong bảng Customers
        UPDATE Customers
        SET total_spent = total_spent + p_amount
        WHERE customer_id = p_customer_id;

    EXCEPTION WHEN OTHERS THEN
        RAISE EXCEPTION 'Thêm đơn hàng thất bại: %', SQLERRM;
    END;
END;
$$;
--
-- Gọi Procedure cho khách hàng có id = 1 (Thêm đơn hàng 1200.00)
CALL add_order_and_update_customer(1, 1200.00);

SELECT * FROM Customers;
SELECT * FROM Orders;