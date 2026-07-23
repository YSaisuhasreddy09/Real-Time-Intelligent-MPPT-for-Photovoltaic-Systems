clc;
clear;
close all;

load MPPT_Data.mat

V = out.V_data(:);
I = out.I_data(:);
D = out.D_data.Data(:);

P = V .* I;

X = [V I P]';
Y = D';

xmin = min(X,[],2);
xmax = max(X,[],2);

Xn = (X - xmin) ./ (xmax - xmin + 1e-9);

nin = 3;
nh = 6;
nout = 1;

rng(1);

W1 = 0.1 * randn(nh,nin);
b1 = zeros(nh,1);

W2 = 0.1 * randn(nout,nh);
b2 = 0;

lr = 0.01;
epochs = 5000;

N = size(Xn,2);

for ep = 1:epochs

    Z1 = W1 * Xn + b1;
    A1 = tanh(Z1);

    Yp = W2 * A1 + b2;

    E = Yp - Y;
    loss = mean(E.^2);

    dYp = 2 * E / N;

    dW2 = dYp * A1';
    db2 = sum(dYp,2);

    dA1 = W2' * dYp;
    dZ1 = dA1 .* (1 - A1.^2);

    dW1 = dZ1 * Xn';
    db1 = sum(dZ1,2);

    W1 = W1 - lr * dW1;
    b1 = b1 - lr * db1;

    W2 = W2 - lr * dW2;
    b2 = b2 - lr * db2;

    if mod(ep,500) == 0
        fprintf('Epoch = %d, Loss = %.8f\n', ep, loss);
    end
end

Y_ann = W2 * tanh(W1 * Xn + b1) + b2;

figure;
plot(Y,'b');
hold on;
plot(Y_ann,'r');
grid on;
legend('P&O Duty','ANN Duty');
xlabel('Sample');
ylabel('Duty Cycle');

save ann_mppt_weights.mat W1 b1 W2 b2 xmin xmax