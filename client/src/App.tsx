import { Toaster } from "./components/ui/toaster";
import { Toaster as Sonner } from "./components/ui/sonner";
import { TooltipProvider } from "./components/ui/tooltip";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { BrowserRouter, Routes, Route } from "react-router-dom";
import { StarknetProvider } from "./providers/StarknetProvider";
import { DojoProvider } from "./contexts/DojoContext";
import { DojoProviderWrapper } from "./contexts/DojoProvider";
import { PlayerProvider } from "./contexts/PlayerContext";
import Index from "./pages/Index";
import NotFound from "./pages/NotFound";

const queryClient = new QueryClient();

const App = () => {
  return (
    <QueryClientProvider client={queryClient}>
      <StarknetProvider>
        <DojoProvider>
          <DojoProviderWrapper>
            <PlayerProvider>
              <TooltipProvider>
                <Toaster />
                <Sonner />
                <BrowserRouter>
                  <Routes>
                    <Route path="/" element={<Index />} />
                    <Route path="*" element={<NotFound />} />
                  </Routes>
                </BrowserRouter>
              </TooltipProvider>
            </PlayerProvider>
          </DojoProviderWrapper>
        </DojoProvider>
      </StarknetProvider>
    </QueryClientProvider>
  );
};

export default App;