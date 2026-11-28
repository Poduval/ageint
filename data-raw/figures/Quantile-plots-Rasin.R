library(ggplot2)

# WB ########## 10 3

ggplot() + 
  geom_function(fun = function(x) 1,aes(color="black"),size=1 )  +
  geom_function(fun = function(x) 2,aes(color="blue"),size=1 )+
  geom_function(fun = function(x) 3,aes(color="red"),size=1 )+
  geom_function(fun = function(x) 4,aes(color="yellow"),size=1 )+
  ylim(0,5)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramter, face="bold"), 
                       labels = c(beta ~ " = 1",
                                  beta ~ " = 2",
                                  beta ~ " = 3",
                                  beta ~ " = 4")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=17,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=20))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=17,face = "bold"))




# 1 QAI function of power function distribution ####

ggplot(df,aes(x))+xlim(0,1)+
  stat_function(fun=function(x){- 0.02 * x / (1- x) * log(1-x)},
                aes(color="black"),size=1 )+
  stat_function(fun=function(x){- 0.2 * x / (1- x) * log(1-x)},
                aes(color="blue"),size=1 )+
  stat_function(fun=function(x){- 2 * x / (1- x) * log(1-x)},
                aes(color="red"),size=1 )+
  stat_function(fun=function(x){- 20 * x / (1- x) * log(1-x)},
                aes(color="yellow"),size=1 )+
  ylim(0,2)+
  scale_color_discrete(name =expression(Parameter, face="bold"),
                       labels = c(beta~"= 0.02", beta~"= 0.20",
                                  beta~"= 2.00",beta~"= 20.0")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=16,face="bold"))+
  theme(
    axis.title.x = element_text(size = 14,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=14,face = "bold"))

# 2 QAI function of Pareto I distribution distribution ####

ggplot(df,aes(x))+
  stat_function(fun=function(x){- 1 / log(1-x)},
                aes(color="black"),size=1 )+
  stat_function(fun=function(x){- 2  /log(1-x)},
                aes(color="blue"),size=1 )+
  stat_function(fun=function(x){-3  / log(1-x)},
                aes(color="red"),size=1 )+
  stat_function(fun=function(x){- 4 / log(1-x)},
                aes(color="yellow"),size=1 )+
  ylim(00,10)+xlim(0.01,1)+
  scale_color_discrete(name =expression(Parameter, face="bold"), 
                       labels = c(alpha~" = 1",alpha~ " = 2",
                                  alpha~ " = 3",alpha~" = 4")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=14,face = "bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=14,face = "bold"))


# 3 QAI function of Uniform distribution distribution ####
b=6; a=1:4
ggplot(df,aes(x))+
  stat_function(fun=function(x){ 1 / (5*(1-x)) },
                aes(color="black"),size=1 )+
  stat_function(fun=function(x){ 1 / (4*(1-x))},
                aes(color="blue"),size=1 )+
  stat_function(fun=function(x){ 1 / (3*(1-x))},
                aes(color="red"),size=1 )+
  stat_function(fun=function(x){ 1 / (2*(1-x))},
                aes(color="yellow"),size=1 )+
  ylim(00,5)+xlim(0.01,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c("a = 1, b = 6",
                                  "a = 2, b = 6",
                                  "a = 3, b = 6",
                                  "a = 4, b = 6")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(H[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=16))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=14,face = "bold"))



ggplot(df,aes(x))+
  stat_function(fun=function(x){ -(1 + 5 * x)  / (5* (1-x) * log(1-x)) },
                aes(color="black"),size=1 )+
  stat_function(fun=function(x){ -(2 + 4 * x)  / (4* (1-x) * log(1-x)) },
                aes(color="blue"),size=1 )+
  stat_function(fun=function(x){ -(3 + 3 * x)  / (3* (1-x) * log(1-x)) },
                aes(color="red"),size=1 )+
  stat_function(fun=function(x){ -(4 + 2 * x)  / (2* (1-x) * log(1-x)) },
                aes(color="yellow"),size=1 )+
  ylim(00,30)+xlim(0.01,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c("a = 1, b = 6",
                                  "a = 2, b = 6",
                                  "a = 3, b = 6",
                                  "a = 4, b = 6")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=20))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=14,face = "bold"))

# rescaled beta distribution ####


##########################################################


fun1=function(x){ (2 - 2 * (1-x)^(-1/2))  / log(1-x) }
fun2=function(x){ (3 - 3 * (1-x)^(-1/3))  / log(1-x) }
fun3=function(x){ (4 - 4 * (1-x)^(-1/4))  / log(1-x) }
fun4=function(x){ (5 - 5 * (1-x)^(-1/5))  / log(1-x) }

ggplot() + 
  geom_function(fun = function(x) fun1(x),aes(color="black"),size=1 )  +
  geom_function(fun = function(x) fun2(x),aes(color="blue"),size=1 )+
  geom_function(fun = function(x) fun3(x),aes(color="red"),size=1 )+
  geom_function(fun = function(x) fun4(x),aes(color="yellow"),size=1 )+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c("c = 2, R = 2",
                                  "c = 3, R = 2",
                                  "c = 4, R = 2",
                                  "c = 5, R = 2")) + 
  theme_classic()+
  ylim(0.85,2.5)+xlim(0.01,1)+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=17,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=20))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=17,face = "bold"))





########################

R=2; c=1:4
ggplot(df,aes(x))+
  stat_function(fun=function(x){ (2/2) / ((1-x)^1/2) },
                aes(color="black"),size=1 )+
  stat_function(fun=function(x){ (3/2) / ((1-x)^1/3) },
                aes(color="blue"),size=1 )+
  stat_function(fun=function(x){ (4/2) / ((1-x)^1/4) },
                aes(color="red"),size=1 )+
  stat_function(fun=function(x){ (5/2) / ((1-x)^1/5) },
                aes(color="yellow"),size=1 )+
  ylim(00,60)+xlim(0.01,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c("c = 2, R = 2",
                                  "c = 3, R = 2",
                                  "c = 4, R = 2",
                                  "c = 5, R = 2")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(H[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=17,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=14,face = "bold"))


ggplot(df,aes(x))+
  stat_function(fun=function(x){ (2 - 2 * (1-x)^(-1/2))  / log(1-x) },
                aes(color="black"),size=1 )+
  stat_function(fun=function(x){ (3 - 3 * (1-x)^(-1/3))  / log(1-x) },
                aes(color="blue"),size=1 )+
  stat_function(fun=function(x){ (4 - 4 * (1-x)^(-1/4))  / log(1-x) },
                aes(color="red"),size=1 )+
  stat_function(fun=function(x){ (5 - 5 * (1-x)^(-1/5))  / log(1-x) },
                aes(color="yellow"),size=1 )+
  ylim(0.85,2.5)+xlim(0.01,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c("c = 2, R = 2",
                                  "c = 3, R = 2",
                                  "c = 4, R = 2",
                                  "c = 5, R = 2")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(H[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=17,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=20))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=14,face = "bold"))


# 7, 8 Pareto II distribution #### 

alpha=6; c=2:5
ggplot(df,aes(x))+
  stat_function(fun=function(x){(2/6) * (1-x)^(-1/2) },
                aes(color="black"),size=1 )+
  stat_function(fun=function(x){(3/6) * (1-x)^(-1/3) },
                aes(color="blue"),size=1 )+
  stat_function(fun=function(x){(4/6) * (1-x)^(-1/4) },
                aes(color="red"),size=1 )+
  stat_function(fun=function(x){(5/6) * (1-x)^(-1/5) },
                aes(color="yellow"),size=1 )+
  ylim(0.20,1.75)+xlim(0.01,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c(alpha ~ "= 6, c = 2",
                                  alpha ~ "= 6, c = 3",
                                  alpha ~ "= 6, c = 4",
                                  alpha ~ "= 6, c = 5")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(H[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=18,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=16,face = "bold"))


ggplot(df,aes(x))+
  stat_function(fun=function(x){ (-2 * ( (1-x)^(-1/2) )-1)/ log(1-x) },
                aes(color="black"),size=1 )+
  stat_function(fun=function(x){ (-3 * ( (1-x)^(-1/3) )-1)/ log(1-x) },
                aes(color="blue"),size=1 )+
  stat_function(fun=function(x){ (-4 * ( (1-x)^(-1/4) )-1)/ log(1-x) },
                aes(color="red"),size=1 )+
  stat_function(fun=function(x){ (-5 * ( (1-x)^(-1/5) )-1)/ log(1-x) },
                aes(color="yellow"),size=1 )+
  ylim(3,30)+xlim(0.0,.9)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c("c = 2",
                                  "c = 3",
                                  "c = 4",
                                  "c = 5")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=17,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=20))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=17,face = "bold"))


# 9, 10 inverse Weibull distribution #### 

alpha=6; c=2:5
ggplot(df,aes(x))+
  stat_function(fun=function(x){(2 * x * (-log(x))^ ( 1/2 +1)) / (6 * (1-x) ) },
                aes(color="black"),size=1 )+
  stat_function(fun=function(x){(3 * x * (-log(x))^ ( 1/3 +1)) / (6 * (1-x) ) },
                aes(color="blue"),size=1 )+
  stat_function(fun=function(x){(4 * x * (-log(x))^ ( 1/4 +1)) / (6 * (1-x) ) },
                aes(color="red"),size=1 )+
  stat_function(fun=function(x){(5 * x * (-log(x))^ ( 1/5 +1)) / (6 * (1-x) ) },
                aes(color="yellow"),size=1 )+
  ylim(00,0.6)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c(lambda ~ "= 2, "~sigma~" = 6",
                                  lambda ~ "= 3, "~sigma~" = 6",
                                  lambda ~ "= 4, "~sigma~" = 6",
                                  lambda ~ "= 5, "~sigma~" = 6")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(H[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=18,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=16,face = "bold"))


ggplot(df,aes(x))+
  stat_function(fun=function(x){(2 * x * (log(x))) / ( (1-x) * log(1-x) ) },
                aes(color="black"),size=1 )+
  stat_function(fun=function(x){(3 * x * (log(x))) / ( (1-x) * log(1-x) ) },
                aes(color="blue"),size=1 )+
  stat_function(fun=function(x){(4 * x * (log(x))) / ( (1-x) * log(1-x) ) },
                aes(color="red"),size=1 )+
  stat_function(fun=function(x){(5 * x * (log(x))) / ( (1-x) * log(1-x) ) },
                aes(color="yellow"),size=1 )+
  ylim(00,10)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramter, face="bold"), 
                       labels = c(lambda ~ " = 2",
                                  lambda ~ " = 3",
                                  lambda ~ " = 4",
                                  lambda ~ " = 5")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=17,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=20))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=17,face = "bold"))


# 11,12, 13 Govindarajulu distribution #### 

sigma=6; beta<1
ggplot(df,aes(x))+
  stat_function(fun= function(x){ (sigma * (1 - x ) * ( .2 * (.2 + 1) * x^(.2-1) - .2 * (.2+1) * x^.2))^(-1) },
                aes(color="black"),size=1 )+
  stat_function(fun= function(x){ (sigma * (1 - x ) * ( .4 * (.4 + 1) * x^(.4-1) - .4 * (.4+1) * x^.4))^(-1) },
                aes(color="blue"),size=1 )+
  stat_function(fun= function(x){ (sigma * (1 - x ) * ( .6 * (.6 + 1) * x^(.6-1) - .6 * (.6+1) * x^.6))^(-1) },
                aes(color="red"),size=1 )+
  stat_function(fun= function(x){ (sigma * (1 - x ) * ( .8 * (.8 + 1) * x^(.8-1) - .8 * (.8+1) * x^.8))^(-1) },
                aes(color="yellow"),size=1 )+
  ylim(00,10)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c(beta ~ "= 0.2, "~sigma~" = 6",
                                  beta ~ "= 0.4, "~sigma~" = 6",
                                  beta ~ "= 0.6, "~sigma~" = 6",
                                  beta ~ "= 0.8, "~sigma~" = 6")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(H[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=18,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=16,face = "bold"))

sigma=6; beta<1
ggplot(df,aes(x))+
  stat_function(fun= function(x){ (sigma * (1 - x ) * ( 2.2 * (2.2 + 1) * x^(2.2-1) - 2.2 * (2.2+1) * x^2.2))^(-1) },
                aes(color="black"),size=1 )+
  stat_function(fun= function(x){ (sigma * (1 - x ) * ( 2.4 * (2.4 + 1) * x^(2.4-1) - 2.4 * (2.4+1) * x^2.4))^(-1) },
                aes(color="blue"),size=1 )+
  stat_function(fun= function(x){ (sigma * (1 - x ) * ( 2.6 * (2.6 + 1) * x^(2.6-1) - 2.6 * (2.6+1) * x^2.6))^(-1) },
                aes(color="red"),size=1 )+
  stat_function(fun= function(x){ (sigma * (1 - x ) * ( 2.8 * (2.8 + 1) * x^(2.8-1) - 2.8 * (2.8+1) * x^2.8))^(-1) },
                aes(color="yellow"),size=1 )+
  ylim(00,2)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c(beta ~ "= 2.2, "~sigma~" = 6",
                                  beta ~ "= 2.4, "~sigma~" = 6",
                                  beta ~ "= 2.6, "~sigma~" = 6",
                                  beta ~ "= 2.8, "~sigma~" = 6")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(H[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=18,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=16,face = "bold"))



ggplot(df,aes(x))+
  stat_function(fun=function(x){(x * (.2 * (1-x)-1))/(.2 * (1 +.2) * (x-1)^2 * log(1-x)) },
                aes(color="black"),size=1 )+
  stat_function(fun=function(x){(x * (2 * (1-x)-1))/(2 * (1 +2) * (x-1)^2 * log(1-x))},
                aes(color="blue"),size=1 )+
  stat_function(fun=function(x){(x * (1.2 * (1-x)-1))/(1.2 * (1 +1.2) * (x-1)^2 * log(1-x))},
                aes(color="red"),size=1 )+
  stat_function(fun=function(x){(x * (.4 * (1-x)-1))/(.4 * (1 +.4) * (x-1)^2 * log(1-x))},
                aes(color="yellow"),size=1 )+
  ylim(-01,50)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramter, face="bold"), 
                       labels = c(beta ~ " = 0.2",
                                  beta ~ " = 0.4",
                                  beta ~ " = 1.2",
                                  beta ~ " = 2.2")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=17,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=20))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=17,face = "bold"))

# 14,15, 16 Generailized Lambda distribution #### 

# lambda_1=6; lambda_2=5; alpha=11

ggplot(df,aes(x))+
  stat_function(fun= function(x){5 *( (1-x) * ( 2 * (1-x)^(2-1) + 1 ))^(-1) },
                aes(color="black"),size=1 )+
  stat_function(fun= function(x){5 *( (1-x) * ( 3 * (1-x)^(3-1) + 1 ))^(-1) },
                aes(color="blue"),size=1 )+
  stat_function(fun= function(x){5 *( (1-x) * ( 4 * (1-x)^(4-1) + 1 ))^(-1) },
                aes(color="red"),size=1 )+
  stat_function(fun= function(x){5 *( (1-x) * ( 5 * (1-x)^(5-1) + 1 ))^(-1) },
                aes(color="yellow"),size=1 )+
  ylim(00,20)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c( alpha ~ "= 2, "~lambda[1]~" = 5",
                                   alpha ~ "= 3, "~lambda[1]~" = 5",
                                   alpha ~ "= 4, "~lambda[1]~" = 5",
                                   alpha ~ "= 5, "~lambda[1]~" = 5")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(H[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=18,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=16,face = "bold"))

ggplot(df,aes(x))+
  stat_function(fun= function(x){ ( 6 - (1-x)^(0.002)  + x - 1)/ ((-0.00200 * (1-x)^0.00200 + x - 1)* log(1-x))},
                aes(color="black"),size=1 )+
  stat_function(fun= function(x){ (6 * 6 - (1-x)^(0.003)  + x - 1)/ ((-0.00300 * (1-x)^0.00300 + x - 1)* log(1-x))},
                aes(color="blue"),size=1 )+
  stat_function(fun= function(x){ (7 * 60 - (1-x)^(0.004)  + x - 1)/ ((-0.00400 * (1-x)^0.00400 + x - 1)* log(1-x))},
                aes(color="red"),size=1 )+
  stat_function(fun= function(x){ (.8 * .6 - (1-x)^(0.005)  + x - 1)/ ((-0.00500 * (1-x)^0.00500 + x - 1)* log(1-x))},
                aes(color="yellow"),size=1 )+
  xlim(0.1,1)+ 
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c( alpha ~ "= 200, "~lambda[1]~" = 5," ~lambda[2]~" = 6",
                                   alpha ~ "= 300, "~lambda[1]~" = 6," ~lambda[2]~" = 6",
                                   alpha ~ "= 400, "~lambda[1]~" = 7," ~lambda[2]~" = 6",
                                   alpha ~ "= 500, "~lambda[1]~" = 8," ~lambda[2]~" = 6"))+
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=18,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=16,face = "bold"))



# alpha to infinity
ggplot(df,aes(x))+
  stat_function(fun= function(x){ (5 * 6 - (1-x)^(200)  + x - 1)/ ((-200 * (1-x)^200 + x - 1)* log(1-x))},
                aes(color="black"),size=1 )+
  stat_function(fun= function(x){ (6 * 6 - (1-x)^(300)  + x - 1)/ ((-300 * (1-x)^300 + x - 1)* log(1-x))},
                aes(color="blue"),size=1 )+
  stat_function(fun= function(x){ (7 * 6 - (1-x)^(400)  + x - 1)/ ((-400 * (1-x)^400 + x - 1)* log(1-x))},
                aes(color="red"),size=1 )+
  stat_function(fun= function(x){ (8 * 6 - (1-x)^(500)  + x - 1)/ ((-500 * (1-x)^500 + x - 1)* log(1-x))},
                aes(color="yellow"),size=1 )+
  ylim(80,300)+xlim(0.01,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c( alpha ~ "= 200, "~lambda[1]~" = 5," ~lambda[2]~" = 6",
                                   alpha ~ "= 300, "~lambda[1]~" = 6," ~lambda[2]~" = 6",
                                   alpha ~ "= 400, "~lambda[1]~" = 7," ~lambda[2]~" = 6",
                                   alpha ~ "= 500, "~lambda[1]~" = 8," ~lambda[2]~" = 6"))+
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=18,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=16,face = "bold"))



# 17 Linear hazard distribution #### 

# a=6; b=2:6; alpha=11
ggplot(df,aes(x))+
  stat_function(fun= function(x){6 + 2 * x },
                aes(color="black"),size=1 )+
  stat_function(fun= function(x){6 + 3 * x },
                aes(color="blue"),size=1 )+
  stat_function(fun= function(x){6 + 4 * x },
                aes(color="red"),size=1 )+
  stat_function(fun= function(x){6 + 5 * x },
                aes(color="yellow"),size=1 )+
  ylim(05.9,10)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c( a ~ "= 60, "~b~" = 20",
                                   a ~ "= 60, "~b~" = 30",
                                   a ~ "= 60, "~b~" = 40",
                                   a ~ "= 60, "~b~" = 50")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(H[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=18,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=16,face = "bold"))


# 18 Linear hazard distribution #### 


##########################################################




fun1=function(x){ - ((60 * 20 * x)/ (60 + 20)) * ( ( log( ( 60 * 20 * x) / (60 - 20 * x ) ) ) / log(1- x) ) }
fun2=function(x){ - ((60 * 30 * x)/ (60 + 30)) * ( ( log( ( 60 * 30 * x) / (60 - 30 * x ) ) ) / log(1- x) ) }
fun3=function(x){ - ((60 * 40 * x)/ (60 + 40)) * ( ( log( ( 60 * 40 * x) / (60 - 40 * x ) ) ) / log(1- x) ) }
fun4=function(x){ - ((60 * 50 * x)/ (60 + 50)) * ( ( log( ( 60 * 50 * x) / (60 - 50 * x ) ) ) / log(1- x) ) }

ggplot() + 
  geom_function(fun = function(x) fun1(x),aes(color="black"),size=1 )  +
  geom_function(fun = function(x) fun2(x),aes(color="blue"),size=1 )+
  geom_function(fun = function(x) fun3(x),aes(color="red"),size=1 )+
  geom_function(fun = function(x) fun4(x),aes(color="yellow"),size=1 )+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c( a ~ "= 60, "~b~" = 20",
                                   a ~ "= 60, "~b~" = 30",
                                   a ~ "= 60, "~b~" = 40",
                                   a ~ "= 60, "~b~" = 50")) + 
  theme_classic()+
  ylim(0,75)+xlim(0.0,1)+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=17,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=20))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=17,face = "bold"))



########################

# a=6; b=2:6; alpha=11
ggplot(df,aes(x))+
  stat_function(fun= function(x){ - ((60 * 20 * x)/ (60 + 20)) * ( ( log( ( 60 * 20 * x) / (60 - 20 * x ) ) ) / log(1- x) ) },
                aes(color="black"),size=1 )+
  stat_function(fun= function(x){ - ((60 * 30 * x)/ (60 + 30)) * ( ( log( ( 60 * 30 * x) / (60 - 30 * x ) ) ) / log(1- x) ) },
                aes(color="blue"),size=1 )+
  stat_function(fun= function(x){ - ((60 * 40 * x)/ (60 + 40)) * ( ( log( ( 60 * 40 * x) / (60 - 40 * x ) ) ) / log(1- x) ) },
                aes(color="red"),size=1 )+
  stat_function(fun= function(x){ - ((60 * 50 * x)/ (60 + 50)) * ( ( log( ( 60 * 50 * x) / (60 - 50 * x ) ) ) / log(1- x) ) },
                aes(color="yellow"),size=1 )+
  ylim(0,75)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c( a ~ "= 60, "~b~" = 20",
                                   a ~ "= 60, "~b~" = 30",
                                   a ~ "= 60, "~b~" = 40",
                                   a ~ "= 60, "~b~" = 50")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=18,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=16,face = "bold"))


# 19 Linear MLR distribution #### 

# c=6; b=2:6; mu=2:6
ggplot(df,aes(x))+
  stat_function(fun= function(x){ (-2 * (2 * x - 1) + 5)^(-1)},
                aes(color="black"),size=1 )+
  stat_function(fun= function(x){ (0 * (2 * x - 1) + 5)^(-1)},
                aes(color="blue"),size=1 )+
  stat_function(fun= function(x){ (2 * (2 * x - 1) + 5)^(-1)},
                aes(color="red"),size=1 )+
  ylim(0.1,.35)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c( mu ~ "= 5, "~ c ~" = -2",
                                   mu ~ "= 5, "~ c ~" = 0",
                                   mu ~ "= 5, "~ c ~" = +2")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(H[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=18,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=16,face = "bold"))


# 20 Linear MLR distribution #### 

# c=-2,0,2;  mu=5
ggplot(df,aes(x))+
  stat_function(fun= function(x){(( -2 + 5) * log(1-x) - 2 * 2 * x )/ ( log(1-x) * ( -2 * ( 2 * x -1 ) + 5))},
                aes(color="black"),size=1 )+
  stat_function(fun= function(x){(( 0 + 5) * log(1-x) + 0 * 2 * x )/ ( log(1-x) * ( 0 * ( 2 * x -1 ) + 5))},
                aes(color="blue"),size=1 )+
  stat_function(fun= function(x){(( 2 + 5) * log(1-x) + 2 * 2 * x )/ ( log(1-x) * ( 2 * ( 2 * x -1 ) + 5))},
                aes(color="red"),size=1 )+
  ylim(0.75,1.4)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c( mu ~ "= 5, "~ c ~" = -2",
                                   mu ~ "= 5, "~ c ~" = 0",
                                   mu ~ "= 5, "~ c ~" = +2")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=18,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=16,face = "bold"))

# 19 Linear MLR distribution #### 

fun1=function(x){ (-2 * (2 * x - 1) + 5)^(-1)}
fun2=function(x){ (0 * (2 * x - 1) + 5)^(-1)}
fun3=function(x){ (2 * (2 * x - 1) + 5)^(-1)}


ggplot() + theme_classic()+
  geom_function(fun = function(x) fun1(x),aes(color="black"),size=1 )  +
  geom_function(fun = function(x) fun2(x),aes(color="blue"),size=1 )+
  geom_function(fun = function(x) fun3(x),aes(color="red"),size=1 )+
  ylim(0.1,.35)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c( mu ~ "= 5, "~ c ~" = -2",
                                   mu ~ "= 5, "~ c ~" = 0",
                                   mu ~ "= 5, "~ c ~" = +2")) + 
  labs(x=expression(u, face="bold"),
       y=expression(H[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=17,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=20))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=17,face = "bold"))


fun1=function(x){(( -2 + 5) * log(1-x) - 2 * 2 * x )/ ( log(1-x) * ( -2 * ( 2 * x -1 ) + 5))}
fun2=function(x){(( 0 + 5) * log(1-x) + 0 * 2 * x )/ ( log(1-x) * ( 0 * ( 2 * x -1 ) + 5))}
fun3=function(x){(( 2 + 5) * log(1-x) + 2 * 2 * x )/ ( log(1-x) * ( 2 * ( 2 * x -1 ) + 5))}



ggplot() + theme_classic()+
  geom_function(fun = function(x) fun1(x),aes(color="black"),size=1 )  +
  geom_function(fun = function(x) fun2(x),aes(color="blue"),size=1 )+
  geom_function(fun = function(x) fun3(x),aes(color="red"),size=1 )+
  ylim(0.75,1.4)+xlim(0.0,1)+
  scale_color_discrete(name =expression(Paramters, face="bold"), 
                       labels = c( mu ~ "= 5, "~ c ~" = -2",
                                   mu ~ "= 5, "~ c ~" = 0",
                                   mu ~ "= 5, "~ c ~" = +2")) + 
  theme_classic()+
  labs(x=expression(u, face="bold"),
       y=expression(L[Q [X]](u )), face="bold")+
  theme(plot.title = element_text(size = 16,face="bold"))+
  guides(linetype = FALSE)+
  theme(legend.title = element_text(size=18,face="bold"))+
  theme(
    axis.title.x = element_text(size = 16,face="bold"),
    axis.text.x = element_text(size = 14,face="bold"),
    axis.text.y = element_text(size = 14,face="bold"),
    axis.title.y = element_text(size = 14,face="bold"))+
  guides(color = guide_legend(override.aes = list(size = 1)))+
  theme(legend.text = element_text(size=16,face = "bold"))
