import { toast } from "sonner";

export const useTransactionToast = () => {
  const showTransactionToast = (
    txHash: string,
    action: string,
    status: "pending" | "success" | "error" = "pending"
  ) => {
    const explorerUrl = `https://sepolia.voyager.online/tx/${txHash}`;

    if (status === "pending") {
      toast.loading(`${action} - Transaction Sent! 📤`, {
        description: "Your transaction is being processed...",
        duration: 5000,
      });
    } else if (status === "success") {
      toast.success(`${action} - Success! ✅`, {
        description: "Transaction confirmed on Sepolia!",
        action: {
          label: "View on Voyager →",
          onClick: () => window.open(explorerUrl, "_blank"),
        },
        duration: 5000,
      });
    } else {
      toast.error(`${action} - Failed ❌`, {
        description: "Transaction failed. Please try again.",
        duration: 5000,
      });
    }
  };

  return { showTransactionToast };
};