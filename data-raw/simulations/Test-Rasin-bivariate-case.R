
# 1 Initialize ====
devtools::load_all()
library(dplyr)
library(ggplot2)
library(xtable)

# 2 Random samples ====

m=1000
system.time(n <- list(
  n50 = lapply(rep(50, m), rsKDE2, Betax= 1, Betay= 2, rho= 0.45),
  n100 = lapply(rep(100, m), rsKDE2, Betax= 1, Betay= 2, rho= 0.45),
  n250 = lapply(rep(250, m), rsKDE2, Betax= 1, Betay= 2, rho= 0.45))
  )

r <- bind_rows(
  lapply(n, function(x) rsExtract2(x)$performance), .id = "Size") 
  
# 3 Tabling====
## _Kernel ====

rr1= 
  r %>% 
    filter(Estimator == "Lk",Size=="n50") %>% 
    select(t2,t1,Bias1=Bias, MSE1=MSE)
rr2= 
  r %>% 
  filter(Estimator == "Lk",Size=="n100") %>% 
  select(t2,t1,Bias2=Bias, MSE2=MSE)
rr3= 
  r %>% 
  filter(Estimator == "Lk",Size=="n250") %>% 
  select(t2,t1,Bias3=Bias, MSE3=MSE)

rr1 %>% 
  inner_join(rr2) %>% 
  inner_join(rr3) %>% 
  mutate(Bias1=sprintf("%.2e", Bias1)) %>% 
  mutate(Bias2=sprintf("%.2e", Bias2)) %>% 
  mutate(Bias3=sprintf("%.2e", Bias3)) %>% 
  mutate(MSE1=sprintf("%.2e", MSE1)) %>% 
  mutate(MSE2=sprintf("%.2e", MSE2)) %>% 
  mutate(MSE3=sprintf("%.2e", MSE3)) %>% 
  as.data.frame %>% 
  xtable

## _Empirical ====

rr4= 
  r %>% 
  filter(Estimator == "Ln",Size=="n50") %>% 
  select(t2,t1,Bias1=Bias, MSE1=MSE)
rr5= 
  r %>% 
  filter(Estimator == "Ln",Size=="n100") %>% 
  select(t2,t1,Bias2=Bias, MSE2=MSE)
rr6= 
  r %>% 
  filter(Estimator == "Ln",Size=="n250") %>% 
  select(t2,t1,Bias3=Bias, MSE3=MSE)

rr4 %>% 
  inner_join(rr5) %>% 
  inner_join(rr6) %>% 
  mutate(Bias1=sprintf("%.2e", Bias1)) %>% 
  mutate(Bias2=sprintf("%.2e", Bias2)) %>% 
  mutate(Bias3=sprintf("%.2e", Bias3)) %>% 
  mutate(MSE1=sprintf("%.2e", MSE1)) %>% 
  mutate(MSE2=sprintf("%.2e", MSE2)) %>% 
  mutate(MSE3=sprintf("%.2e", MSE3)) %>% 
  as.data.frame %>% 
  xtable

# 4 Relative Efficiency ====
## _4.1 RE=====

re1=r %>% 
  filter(Estimator=="Ln") %>% 
  select(Size,t2,t1,Bias,MSE)

re2=r %>% 
  filter(Estimator=="Lk") %>% 
  select(Size,t2,t1,
         Bias1=Bias,MSE1=MSE)

re3= re1 %>% inner_join(re2) %>% 
  summarise(Size,t2,t1,RE=MSE/MSE1)

re4= 
  re3 %>% 
  filter(Size=="n50")  %>% select(t2,t1,RE1=RE)
re5= 
  re3 %>% 
  filter(Size=="n100") %>% select(t2,t1,RE2=RE)
re6= 
  re3 %>% 
  filter(Size=="n250") %>% select(t2,t1,RE3=RE)

re4 %>% 
  inner_join(re5) %>% 
  inner_join(re6) %>% 
  mutate(RE1=sprintf("%.2e", RE1)) %>% 
  mutate(RE2=sprintf("%.2e", RE2)) %>% 
  mutate(RE3=sprintf("%.2e", RE3)) %>%  
  as.data.frame %>% 
  xtable

## _4.3 R Bias=====

bre= re1 %>% inner_join(re2) %>% 
  summarise(Size,t2,t1,Rb=abs(Bias/Bias1))

rb1= 
  bre %>% 
  filter(Size=="n50") %>% select(t2,t1,Rb1=Rb)
rb2= 
  bre %>% 
  filter(Size=="n100") %>% select(t2,t1,Rb2=Rb)
rb3= 
  bre %>% 
  filter(Size=="n250") %>% select(t2,t1,Rb3=Rb)

rb1 %>% 
  inner_join(rb2) %>% 
  inner_join(rb3) %>% 
  mutate(RE1=sprintf("%.2e", Rb1)) %>% 
  mutate(RE2=sprintf("%.2e", Rb2)) %>% 
  mutate(RE3=sprintf("%.2e", Rb3)) %>%  
  as.data.frame %>% 
  xtable

# 5 Ggplot ====
## _5.1 Kernel ====
r$Size <- factor(r$Size, levels=c("n50","n100", "n250" ))
levels(r$Size) <-  c("n = 50","n = 100", "n = 250")
r %>% 
  filter(Estimator == "Lk") %>% 
  arrange(Size, t2) %>% 
  ggplot(aes(t1, Bias, group = Size, color = Size)) +
  geom_point() +
  geom_line() +
  facet_wrap(~t2, scales = "free") +
  theme_classic()+
  scale_color_manual(name="Sample Size",
                      values = c("green", "blue","red"),
                      labels = c("n =  50","n = 100", "n = 250")) +
   labs(x=expression(t[1] ),
       y=expression(Bias~"["~tilde(L)~"("~X[1] ~"|"~ X[2]>t[2]~")"~"]"))+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(
    axis.title.x = element_text(size = 18,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 16,face="bold"),
    legend.title=element_text(size=14,face="bold"),
    legend.text = element_text(size=14,face="bold"))

r %>% 
  filter(Estimator == "Lk") %>% 
  arrange(Size, t2) %>% 
  ggplot(aes(t1, MSE, group = Size, color = Size)) +
  geom_point() +
  geom_line() +
  facet_wrap(~t2, scales = "free") +
  theme_classic()+
  scale_color_manual(name="Sample Size",
                     values = c("green", "blue","red"),
                     labels = c("n =  50","n = 100", "n = 250")) +
  labs(x=expression(t[1] ),
       y=expression(MSE~"["~tilde(L)~"("~X[1] ~"|"~ X[2]>t[2]~")"~"]"))+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(
    axis.title.x = element_text(size = 18,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 16,face="bold"),
    legend.title=element_text(size=14,face="bold"),
    legend.text = element_text(size=14,face="bold"))


## _5.1 Empirical ====

r %>% 
  filter(Estimator == "Ln") %>% 
  arrange(Size, t2) %>% 
  ggplot(aes(t1, Bias, group = Size, color = Size)) +
  geom_point() +
  geom_line() +
  facet_wrap(~t2, scales = "free") +
  theme_classic()+
  scale_color_manual(name="Sample Size",
                     values = c("green", "blue","red"),
                     labels = c("n =   50","n = 100", "n = 250")) +
  labs(x=expression(t[1] ),
       y=expression(Bias~"["~hat(L)~"("~X[1] ~"|"~ X[2]>t[2]~")"~"]"))+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(
    axis.title.x = element_text(size = 18,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 16,face="bold"),
    legend.title=element_text(size=14,face="bold"),
    legend.text = element_text(size=14,face="bold"))



r %>% 
  filter(Estimator == "Ln") %>% 
  arrange(Size, t2) %>% 
  ggplot(aes(t1, MSE, group = Size, color = Size)) +
  geom_point() +
  geom_line() +
  facet_wrap(~t2, scales = "free") +
  theme_classic()+
  scale_color_manual(name="Sample Size",
                     values = c("green", "blue","red"),
                     labels = c("n =   50","n = 100", "n = 250")) +
  labs(x=expression(t[1] ),
       y=expression(MSE~"["~hat(L)~"("~X[1] ~"|"~ X[2]>t[2]~")"~"]"))+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(
    axis.title.x = element_text(size = 18,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 16,face="bold"),
    legend.title=element_text(size=14,face="bold"),
    legend.text = element_text(size=14,face="bold"))


## _5.2 RE ====

re3$Size <- factor(re3$Size, levels=c("n50","n100", "n250" ))
levels(re3$Size) <-  c("n = 50","n = 100", "n = 250")
re3 %>% 
  arrange(Size, t2) %>% 
  ggplot(aes(t1, RE, group = Size, color = Size)) +
  geom_point() +
  geom_line() +
  facet_wrap(~t2, scales = "free") +
  theme_classic()+
  scale_color_manual(name="Sample Size",
                     values = c("green", "blue","red"),
                     labels = c("n =   50","n = 100", "n = 250")) +
  labs(x=expression(t[1] ),
       y=expression(RE~"["~tilde(L)~"("~X[1] ~"|"~ X[2]>t[2]~")"~","~hat(L)~"("~X[1] ~"|"~ X[2]>t[2]~")"~"]"))+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(
    axis.title.x = element_text(size = 18,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 16,face="bold"),
    legend.title=element_text(size=14,face="bold"),
    legend.text = element_text(size=14,face="bold"))

# Exporting 7 4
